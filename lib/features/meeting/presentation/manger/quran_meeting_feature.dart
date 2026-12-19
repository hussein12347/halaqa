import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:halaqa/core/helpers/hive_helper.dart';
import 'package:halaqa/features/meeting/data/models/meeting_models.dart';
import 'package:halaqa/features/meeting/data/models/mushaf_stroke.dart';
import 'package:halaqa/features/meeting/data/models/saved_html_model.dart';
import 'package:halaqa/features/meeting/data/models/saved_pdf_model.dart';
import 'package:halaqa/features/meeting/data/services/meeting_mushaf_extension.dart';
import 'package:halaqa/features/quran/data/models/notes_model.dart';
import 'package:halaqa/features/quran/data/models/tasmee_error_model.dart';
import 'package:halaqa/features/quran/data/services/quran_tasmee_service.dart';
import 'package:p2p_rooms/meeting_ui.dart';
import 'package:p2p_rooms/p2p_rooms.dart';
import 'package:path_provider/path_provider.dart';
import 'package:qcf_quran_plus/qcf_quran_plus.dart';
import 'package:quran_tarteel/quran_tarteel.dart';

/// Live recitation state of a student streamed to the teacher.
@immutable
class StudentRecitationState {
  const StudentRecitationState({
    this.isListening = false,
    this.isInitializing = false,
    this.currentSurah,
    this.currentAyah,
    this.statusMessage,
    this.errorMessage,
    this.highlights = const [],
    this.mistakes = const [],
  });

  final bool isListening;
  final bool isInitializing;
  final int? currentSurah;
  final int? currentAyah;
  final String? statusMessage;
  final String? errorMessage;
  final List<WordHighlight> highlights;
  final List<TasmeeMistakeItem> mistakes;

  TasmeeMistakeItem? mistakeForWord(int surah, int ayah, int wordIndex) {
    for (final m in mistakes) {
      if (m.surah == surah && m.ayah == ayah && m.wordIndex == wordIndex) {
        return m;
      }
    }
    return null;
  }
}

/// Manages synchronized Interactive Mushaf, teacher notes on students, and
/// remote/live student Tasmee' inside a P2P meeting.
class QuranMeetingFeature extends ChangeNotifier {
  QuranMeetingFeature({required this.meeting});

  final MeetingSessionInfo meeting;

  MeetingRoomController? _room;
  Room? _p2pRoom;
  StreamSubscription<RoomEvent>? _roomEventsSub;
  MeetingMushafExtension? _extension;

  final List<MushafStroke> _strokes = [];
  final List<MushafStroke> _redoStrokes = [];
  final List<MushafStroke> _pdfStrokes = [];
  final List<MushafStroke> _pdfRedoStrokes = [];
  final Map<String, List<NotesModel>> _studentNotes = {};
  final Map<String, List<TasmeeErrorModel>> _studentErrors = {};
  final Map<String, StudentRecitationState> _studentRecitations = {};
  final Map<String, bool> _peerTwoPageSupport = {};
  String? _recitationTeacherId;
  bool _isListeningTasmee = false;

  bool _isOpen = false;
  bool _isRecitationStageOpen = false;
  bool _isPdfOpen = false;
  bool _isHtmlOpen = false;
  bool _isFullScreen = false;
  bool _isTwoPage = false;
  bool? _lastReportedSelfCanTwoPage;
  int _page = 1;

  String? _activePdfId;
  String? _activePdfName;
  String? _activePdfPath;
  int _activePdfSize = 0;
  int _pdfPage = 1;
  bool _isReceivingPdf = false;
  double _pdfReceiveProgress = 0;
  bool _savePdfAnnotations = false;
  bool _openedFromLocalCache = false;
  Uint8List? _activePdfBytes;

  String? _activeHtmlId;
  String? _activeHtmlName;
  String? _activeHtmlPath;
  int _activeHtmlSize = 0;
  bool _isReceivingHtml = false;
  double _htmlReceiveProgress = 0;
  Uint8List? _activeHtmlBytes;
  final StreamController<Map<String, dynamic>> _htmlDomEvents =
      StreamController<Map<String, dynamic>>.broadcast();

  void bind(MeetingRoomController room) {
    _room = room;
    room.addListener(notifyListeners);
  }

  bool get isHost => _room?.isHost ?? meeting.isHost;
  List<ParticipantInfo> get participants => _room?.participants ?? const [];

  bool get isMushafOpen => _isOpen;
  bool get isRecitationStageOpen => _isRecitationStageOpen;
  bool get isPdfOpen => _isPdfOpen;
  bool get isHtmlOpen => _isHtmlOpen;
  bool get isMushafFullScreen =>
      (_isOpen || _isRecitationStageOpen || _isPdfOpen || _isHtmlOpen) &&
      _isFullScreen;
  bool get isMushafTwoPage => _isTwoPage;
  int get mushafPage => _page;
  List<MushafStroke> get mushafStrokes => List.unmodifiable(_strokes);
  String? get activePdfId => _activePdfId;
  String? get activePdfName => _activePdfName;
  String? get activePdfPath => _activePdfPath;
  int get pdfPage => _pdfPage;
  List<MushafStroke> get pdfStrokes => List.unmodifiable(_pdfStrokes);
  bool get isReceivingPdf => _isReceivingPdf;
  double get pdfReceiveProgress => _pdfReceiveProgress;
  bool get savePdfAnnotations => _savePdfAnnotations;
  bool get openedFromLocalCache => _openedFromLocalCache;
  String? get activeHtmlId => _activeHtmlId;
  String? get activeHtmlName => _activeHtmlName;
  String? get activeHtmlPath => _activeHtmlPath;
  bool get isReceivingHtml => _isReceivingHtml;
  double get htmlReceiveProgress => _htmlReceiveProgress;
  Stream<Map<String, dynamic>> get htmlDomEvents => _htmlDomEvents.stream;
  bool get allStudentsSupportTwoPage =>
      _peerTwoPageSupport.values.every((v) => v);

  List<NotesModel> notesForStudent(String studentId) =>
      List.unmodifiable(_studentNotes[studentId] ?? const []);

  List<TasmeeErrorModel> errorsForStudent(String studentId) =>
      List.unmodifiable(_studentErrors[studentId] ?? const []);

  StudentRecitationState recitationForStudent(String studentId) =>
      _studentRecitations[studentId] ?? const StudentRecitationState();

  RoomExtension createExtension(Room room) {
    _p2pRoom = room;
    unawaited(_roomEventsSub?.cancel());
    _roomEventsSub = room.events.listen(
      (event) {
        if (event is FileOffered) {
          unawaited(_handleIncomingFileOffer(event.offer));
        }
      },
      onError: (_) {},
    );
    _peerTwoPageSupport.clear();
    _lastReportedSelfCanTwoPage = null;
    return _extension = MeetingMushafExtension(
      isHost: room.isHost,
      selfId: room.selfId,
      onNoteUpsert: (note) {
        unawaited(HiveHelper.addNote(note));
      },
      onNoteDelete: (noteId) {
        unawaited(HiveHelper.deleteNote(noteId));
      },
      onStudentNotesRequested: HiveHelper.getAllNotes,
      onStudentNotesReceived: (studentId, notes) {
        _studentNotes[studentId] = List<NotesModel>.from(notes);
        notifyListeners();
      },
      onBoardStateChanged: ({required isOpen, required page, twoPage}) {
        _isOpen = isOpen;
        if (!isOpen) _isFullScreen = false;
        _page = page;
        if (twoPage != null) _isTwoPage = twoPage;
        notifyListeners();
      },
      onPeerTwoPageCapabilityChanged: (peerId, canTwoPage) {
        _peerTwoPageSupport[peerId] = canTwoPage;
        if (isHost && !canTwoPage && _isTwoPage) {
          unawaited(
            setInteractiveMushaf(
              isOpen: _isOpen,
              page: _page,
              twoPage: false,
            ),
          );
        } else {
          notifyListeners();
        }
      },
      onPeerDisconnected: (peerId) {
        _peerTwoPageSupport.remove(peerId);
        _studentRecitations.remove(peerId);
        notifyListeners();
      },
      onStrokeAdded: (stroke) {
        if (_strokes.any((s) => s.id == stroke.id)) return;
        _strokes.add(stroke);
        notifyListeners();
      },
      onStrokeRemoved: (strokeId) {
        _strokes.removeWhere((s) => s.id == strokeId);
        notifyListeners();
      },
      onPageCleared: (page) {
        _strokes.removeWhere((s) => s.page == page);
        notifyListeners();
      },
      onSnapshotRequested: () => {
        't': 'snapshot_sync',
        'open': _isOpen,
        'page': _page,
        'twoPage': _isTwoPage,
        'strokes': [for (final s in _strokes) s.toJson()],
        'pdfOpen': _isPdfOpen,
        'pdfId': _activePdfId,
        'pdfName': _activePdfName,
        'pdfSize': _activePdfSize,
        'pdfPage': _pdfPage,
        'pdfStrokes': [for (final s in _pdfStrokes) s.toJson()],
        'htmlOpen': _isHtmlOpen,
        'htmlId': _activeHtmlId,
        'htmlName': _activeHtmlName,
        'htmlSize': _activeHtmlSize,
      },
      onRecitationStartRequested: ({
        required teacherId,
        required startSurah,
        required startAyah,
        required endSurah,
        required endAyah,
        required hideWords,
        required tajweedCheck,
      }) {
        unawaited(
          _handleRemoteRecitationStart(
            teacherId: teacherId,
            startSurah: startSurah,
            startAyah: startAyah,
            endSurah: endSurah,
            endAyah: endAyah,
            hideWords: hideWords,
            tajweedCheck: tajweedCheck,
          ),
        );
      },
      onRecitationStopRequested: () {
        unawaited(_handleRemoteRecitationStop());
      },
      onRecitationClearRequested: () {
        unawaited(_handleRemoteRecitationStop());
      },
      onRecitationSyncReceived: (studentId, payload) {
        _applyStudentRecitationSync(studentId, payload);
      },
      onPdfOfferReceived: ({
        required senderId,
        required pdfId,
        required name,
        required size,
        required page,
      }) {
        unawaited(
          _handlePdfOffer(
            senderId: senderId,
            pdfId: pdfId,
            name: name,
            size: size,
            page: page,
          ),
        );
      },
      onPdfNeedReceived: (peerId, pdfId) {
        unawaited(_handlePdfNeed(peerId, pdfId));
      },
      onPdfStateChanged: ({required isOpen, pdfId, name, required page}) {
        _isPdfOpen = isOpen;
        if (!isOpen) {
          _isFullScreen = false;
        } else {
          _isOpen = false;
          _isRecitationStageOpen = false;
        }
        _pdfPage = page;
        notifyListeners();
      },
      onPdfStrokeAdded: (pdfId, stroke) {
        if (_activePdfId != pdfId) return;
        if (_pdfStrokes.any((s) => s.id == stroke.id)) return;
        _pdfStrokes.add(stroke);
        unawaited(_persistPdfAnnotationsIfEnabled());
        notifyListeners();
      },
      onPdfStrokeRemoved: (pdfId, strokeId) {
        if (_activePdfId != pdfId) return;
        _pdfStrokes.removeWhere((s) => s.id == strokeId);
        unawaited(_persistPdfAnnotationsIfEnabled());
        notifyListeners();
      },
      onPdfPageCleared: (pdfId, page) {
        if (_activePdfId != pdfId) return;
        _pdfStrokes.removeWhere((s) => s.page == page);
        unawaited(_persistPdfAnnotationsIfEnabled());
        notifyListeners();
      },
      onHtmlOfferReceived: ({
        required senderId,
        required htmlId,
        required name,
        required size,
      }) {
        unawaited(
          _handleHtmlOffer(
            senderId: senderId,
            htmlId: htmlId,
            name: name,
            size: size,
          ),
        );
      },
      onHtmlNeedReceived: (peerId, htmlId) {
        unawaited(_handleHtmlNeed(peerId, htmlId));
      },
      onHtmlStateChanged: ({required isOpen}) {
        _isHtmlOpen = isOpen;
        if (!isOpen) {
          _isFullScreen = false;
        } else {
          _isOpen = false;
          _isRecitationStageOpen = false;
          _isPdfOpen = false;
        }
        notifyListeners();
      },
      onHtmlDomEventReceived: (senderId, htmlId, event) {
        if (_activeHtmlId != htmlId) return;
        _htmlDomEvents.add(event);
      },
      onErrorUpsert: (error) {
        unawaited(HiveHelper.addError(error));
      },
      onErrorDelete: (errorId) {
        unawaited(HiveHelper.deleteError(errorId));
      },
      onStudentErrorsRequested: HiveHelper.getAllErrors,
      onStudentErrorsReceived: (studentId, errors) {
        _studentErrors[studentId] = List<TasmeeErrorModel>.from(errors);
        notifyListeners();
      },
    );
  }

  Future<void> _handleRemoteRecitationStart({
    required String teacherId,
    required int startSurah,
    required int startAyah,
    required int endSurah,
    required int endAyah,
    required bool hideWords,
    required bool tajweedCheck,
  }) async {
    _recitationTeacherId = teacherId;
    final tasmee = QuranTasmeeService.instance;
    if (!_isListeningTasmee) {
      _isListeningTasmee = true;
      tasmee.addListener(_broadcastTasmeeToTeacher);
    }
    await tasmee.startTasmee(
      startSurah: startSurah,
      startAyah: startAyah,
      endSurah: endSurah,
      endAyah: endAyah,
      hideWords: hideWords,
      tajweedCheck: tajweedCheck,
    );
    _broadcastTasmeeToTeacher();
  }

  Future<void> _handleRemoteRecitationStop() async {
    final tasmee = QuranTasmeeService.instance;
    if (_isListeningTasmee) {
      tasmee.removeListener(_broadcastTasmeeToTeacher);
      _isListeningTasmee = false;
    }
    if (tasmee.isActive) {
      await tasmee.stopTasmee();
    }
    _recitationTeacherId = null;
  }

  void _broadcastTasmeeToTeacher() {
    final ext = _extension;
    final teacherId = _recitationTeacherId;
    if (ext == null || teacherId == null) return;

    final tasmee = QuranTasmeeService.instance;
    final s = tasmee.currentSurah ?? 1;
    final a = tasmee.currentAyah ?? 1;
    final page = getPageNumber(s, a);
    final pageHighlights = tasmee.buildWordHighlightsForPage(page);

    unawaited(
      ext.sendToPeer(teacherId, {
        't': 'recite_sync',
        'listening': tasmee.isRecording,
        'initializing': tasmee.isPreparing,
        'surah': s,
        'ayah': a,
        'error': tasmee.errorMessage,
        'highlights': [
          for (final h in pageHighlights)
            {
              's': h.surah,
              'v': h.verseNumber,
              'w': h.wordIndex,
              'c': h.backgroundColor?.toARGB32() ?? 0x4410B981,
            },
        ],
        'mistakes': [
          for (final m in tasmee.mistakes)
            {
              's': m.surah,
              'v': m.ayah,
              'w': m.wordIndex,
              't': m.wordText,
              'k': m.verdict.index,
              'r': m.ruleName,
              'sp': m.spokenText,
              'ex': m.expectedText,
            },
        ],
      }),
    );
  }

  void _applyStudentRecitationSync(
    String studentId,
    Map<String, dynamic> payload,
  ) {
    final rawHighlights = payload['highlights'];
    final highlights = <WordHighlight>[];
    if (rawHighlights is List) {
      for (final h in rawHighlights) {
        if (h is Map) {
          highlights.add(
            WordHighlight(
              surah: (h['s'] as num?)?.toInt() ?? 1,
              verseNumber: (h['v'] as num?)?.toInt() ?? 1,
              wordIndex: (h['w'] as num?)?.toInt() ?? 0,
              backgroundColor: Color(
                (h['c'] as num?)?.toInt() ?? 0x4410B981,
              ),
            ),
          );
        }
      }
    }

    final rawMistakes = payload['mistakes'];
    final mistakes = <TasmeeMistakeItem>[];
    if (rawMistakes is List) {
      for (final m in rawMistakes) {
        if (m is Map) {
          final verdictIdx = (m['k'] as num?)?.toInt() ?? 0;
          final verdict = WordEvaluationVerdict.values[verdictIdx.clamp(
            0,
            WordEvaluationVerdict.values.length - 1,
          )];
          mistakes.add(
            TasmeeMistakeItem(
              surah: (m['s'] as num?)?.toInt() ?? 1,
              ayah: (m['v'] as num?)?.toInt() ?? 1,
              wordIndex: (m['w'] as num?)?.toInt() ?? 0,
              wordText: m['t']?.toString() ?? '',
              verdict: verdict,
              ruleName: m['r']?.toString(),
              spokenText: m['sp']?.toString(),
              expectedText: m['ex']?.toString(),
            ),
          );
        }
      }
    }

    _studentRecitations[studentId] = StudentRecitationState(
      isListening: payload['listening'] == true,
      isInitializing: payload['initializing'] == true,
      currentSurah: (payload['surah'] as num?)?.toInt(),
      currentAyah: (payload['ayah'] as num?)?.toInt(),
      errorMessage: payload['error']?.toString(),
      highlights: highlights,
      mistakes: mistakes,
    );
    notifyListeners();
  }

  Future<void> requestStudentNotes(String studentId) async {
    await _extension?.sendToPeer(studentId, {'t': 'notes_request'});
    await _extension?.sendToPeer(studentId, {'t': 'errors_request'});
  }

  Future<void> sendErrorToStudent(
    String studentId,
    TasmeeErrorModel error,
  ) async {
    final list =
        List<TasmeeErrorModel>.from(_studentErrors[studentId] ?? const []);
    final idx = list.indexWhere((e) => e.id == error.id);
    if (idx >= 0) {
      list[idx] = error;
    } else {
      list.add(error);
    }
    _studentErrors[studentId] = list;
    notifyListeners();
    await _extension?.sendToPeer(studentId, {
      't': 'error_upsert',
      'error': error.toJson(),
    });
  }

  Future<void> deleteErrorOnStudent(String studentId, String errorId) async {
    final list =
        List<TasmeeErrorModel>.from(_studentErrors[studentId] ?? const []);
    list.removeWhere((e) => e.id == errorId);
    _studentErrors[studentId] = list;
    notifyListeners();
    await _extension?.sendToPeer(studentId, {
      't': 'error_delete',
      'errorId': errorId,
    });
  }

  Future<void> sendNoteToStudent(String studentId, NotesModel note) async {
    final list = List<NotesModel>.from(_studentNotes[studentId] ?? const []);
    final idx = list.indexWhere((n) => n.id == note.id);
    if (idx >= 0) {
      list[idx] = note;
    } else {
      list.add(note);
    }
    _studentNotes[studentId] = list;
    notifyListeners();
    await _extension?.sendToPeer(studentId, {
      't': 'note_upsert',
      'note': note.toJson(),
    });
  }

  Future<void> deleteNoteOnStudent(String studentId, String noteId) async {
    final list = List<NotesModel>.from(_studentNotes[studentId] ?? const []);
    list.removeWhere((n) => n.id == noteId);
    _studentNotes[studentId] = list;
    notifyListeners();
    await _extension?.sendToPeer(studentId, {
      't': 'note_delete',
      'noteId': noteId,
    });
  }

  Future<void> startStudentRecitation(
    String studentId, {
    required int startSurah,
    required int startAyah,
    required int endSurah,
    required int endAyah,
    required bool hideWords,
    required bool tajweedCheck,
  }) async {
    _studentRecitations[studentId] = StudentRecitationState(
      isInitializing: true,
      currentSurah: startSurah,
      currentAyah: startAyah,
    );
    notifyListeners();
    await _extension?.sendToPeer(studentId, {
      't': 'recite_start',
      'startSurah': startSurah,
      'startAyah': startAyah,
      'endSurah': endSurah,
      'endAyah': endAyah,
      'hideWords': hideWords,
      'tajweedCheck': tajweedCheck,
    });
  }

  Future<void> stopStudentRecitation(String studentId) async {
    final prev = _studentRecitations[studentId];
    if (prev != null) {
      _studentRecitations[studentId] = StudentRecitationState(
        highlights: prev.highlights,
        mistakes: prev.mistakes,
        currentSurah: prev.currentSurah,
        currentAyah: prev.currentAyah,
      );
      notifyListeners();
    }
    await _extension?.sendToPeer(studentId, {'t': 'recite_stop'});
  }

  Future<void> setInteractiveMushaf({
    required bool isOpen,
    int? page,
    bool? twoPage,
  }) async {
    _isOpen = isOpen;
    if (!isOpen) _isFullScreen = false;
    if (page != null) _page = page;
    if (twoPage != null) _isTwoPage = twoPage;
    notifyListeners();
    await _extension?.broadcast({
      't': 'mushaf_state',
      'open': _isOpen,
      'page': _page,
      'twoPage': _isTwoPage,
    });
  }

  void reportSelfTwoPageCapability(bool canTwoPage) {
    if (_lastReportedSelfCanTwoPage == canTwoPage) return;
    _lastReportedSelfCanTwoPage = canTwoPage;
    unawaited(
      _extension?.broadcast({'t': 'peer_caps', 'twoPage': canTwoPage}),
    );
  }

  void setRecitationStageOpen(bool open) {
    _isRecitationStageOpen = open;
    if (!open) _isFullScreen = false;
    notifyListeners();
  }

  void toggleMushafFullScreen() {
    if (!_isOpen && !_isRecitationStageOpen && !_isPdfOpen && !_isHtmlOpen) {
      return;
    }
    _isFullScreen = !_isFullScreen;
    notifyListeners();
  }

  Future<void> toggleMushafTwoPage() async {
    if (!_isOpen) return;
    await setInteractiveMushaf(isOpen: true, twoPage: !_isTwoPage);
  }

  bool canRedoOnPage(int page) => _redoStrokes.any((s) => s.page == page);

  Future<void> addStroke(MushafStroke stroke) async {
    _redoStrokes.removeWhere((s) => s.page == stroke.page);
    _strokes.add(stroke);
    notifyListeners();
    await _extension?.broadcast({
      't': 'draw_stroke',
      'stroke': stroke.toJson(),
    });
  }

  Future<void> eraseStroke(String strokeId) async {
    _strokes.removeWhere((s) => s.id == strokeId);
    notifyListeners();
    await _extension?.broadcast({'t': 'draw_erase', 'strokeId': strokeId});
  }

  Future<void> undoLastStroke(int page) async {
    final idx = _strokes.lastIndexWhere((s) => s.page == page);
    if (idx < 0) return;
    final removed = _strokes.removeAt(idx);
    _redoStrokes.add(removed);
    notifyListeners();
    await _extension?.broadcast({'t': 'draw_erase', 'strokeId': removed.id});
  }

  Future<void> redoLastStroke(int page) async {
    final idx = _redoStrokes.lastIndexWhere((s) => s.page == page);
    if (idx < 0) return;
    final restored = _redoStrokes.removeAt(idx);
    _strokes.add(restored);
    notifyListeners();
    await _extension?.broadcast({
      't': 'draw_stroke',
      'stroke': restored.toJson(),
    });
  }

  Future<void> clearMushafPage(int page) async {
    _strokes.removeWhere((s) => s.page == page);
    _redoStrokes.removeWhere((s) => s.page == page);
    notifyListeners();
    await _extension?.broadcast({'t': 'draw_clear', 'page': page});
  }

  Future<Directory> _pdfCacheDir() async {
    final docs = await getApplicationDocumentsDirectory();
    final dir = Directory('${docs.path}${Platform.pathSeparator}saved_pdfs');
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    return dir;
  }

  Future<File> _pdfFileForId(String pdfId) async {
    final dir = await _pdfCacheDir();
    return File('${dir.path}${Platform.pathSeparator}$pdfId.pdf');
  }

  Future<bool> sharePdfFromPicker() async {
    final files = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: const ['pdf'],
    );
    if (files.isEmpty) return false;
    final picked = files.first;
    final path = picked.path;
    if (path == null || path.isEmpty) return false;
    final bytes = await File(path).readAsBytes();
    if (bytes.isEmpty) return false;

    final pdfId = sha256.convert(bytes).toString().substring(0, 16);
    final fileName = picked.name.isNotEmpty ? picked.name : '$pdfId.pdf';
    final cachedFile = await _pdfFileForId(pdfId);
    if (!await cachedFile.exists() || await cachedFile.length() != bytes.length) {
      await cachedFile.writeAsBytes(bytes, flush: true);
    }

    final existing = HiveHelper.getSavedPdf(pdfId);
    _savePdfAnnotations = existing?.saveAnnotations ?? true;
    _pdfStrokes
      ..clear()
      ..addAll(existing?.decodeStrokes() ?? const []);
    _pdfRedoStrokes.clear();

    await HiveHelper.savePdf(
      SavedPdfModel(
        id: pdfId,
        fileName: fileName,
        filePath: cachedFile.path,
        fileSize: bytes.length,
        savedAt: DateTime.now(),
        saveAnnotations: _savePdfAnnotations,
        strokesJson: SavedPdfModel.encodeStrokes(_pdfStrokes),
      ),
    );

    _activePdfId = pdfId;
    _activePdfName = fileName;
    _activePdfPath = cachedFile.path;
    _activePdfSize = bytes.length;
    _activePdfBytes = bytes;
    _pdfPage = 1;
    _isReceivingPdf = false;
    _openedFromLocalCache = false;
    _isOpen = false;
    _isRecitationStageOpen = false;
    _isPdfOpen = true;
    notifyListeners();

    await _extension?.broadcast({
      't': 'pdf_offer',
      'pdfId': pdfId,
      'name': fileName,
      'size': bytes.length,
      'page': _pdfPage,
    });
    return true;
  }

  Future<void> _handlePdfOffer({
    required String senderId,
    required String pdfId,
    required String name,
    required int size,
    required int page,
  }) async {
    _activePdfId = pdfId;
    _activePdfName = name;
    _activePdfSize = size;
    _pdfPage = page;
    _isOpen = false;
    _isRecitationStageOpen = false;
    _isPdfOpen = true;

    final cachedFile = await _pdfFileForId(pdfId);
    final exists = await cachedFile.exists();
    final matchesSize = exists && (size == 0 || await cachedFile.length() == size);

    final existingRecord = HiveHelper.getSavedPdf(pdfId);
    _savePdfAnnotations = existingRecord?.saveAnnotations ?? false;
    _pdfStrokes.clear();
    _pdfRedoStrokes.clear();
    if (existingRecord != null && existingRecord.saveAnnotations) {
      _pdfStrokes.addAll(existingRecord.decodeStrokes());
    }

    if (matchesSize) {
      _activePdfPath = cachedFile.path;
      _isReceivingPdf = false;
      _openedFromLocalCache = true;
      if (existingRecord == null) {
        await HiveHelper.savePdf(
          SavedPdfModel(
            id: pdfId,
            fileName: name,
            filePath: cachedFile.path,
            fileSize: await cachedFile.length(),
            savedAt: DateTime.now(),
          ),
        );
      }
      notifyListeners();
      return;
    }

    _activePdfPath = null;
    _isReceivingPdf = true;
    _pdfReceiveProgress = 0;
    _openedFromLocalCache = false;
    notifyListeners();
    await _extension?.sendToPeer(senderId, {'t': 'pdf_need', 'pdfId': pdfId});
  }

  Future<void> _handlePdfNeed(String peerId, String pdfId) async {
    final room = _p2pRoom;
    if (room == null) return;
    Uint8List? bytes = (_activePdfId == pdfId) ? _activePdfBytes : null;
    if (bytes == null) {
      final file = await _pdfFileForId(pdfId);
      if (!await file.exists()) return;
      bytes = await file.readAsBytes();
    }
    try {
      await room.sendFileBytes(
        to: peerId,
        name: '$pdfId.pdf',
        bytes: bytes,
        mimeType: 'application/pdf',
        metadata: {
          'pdfId': pdfId,
          'fileName': _activePdfName ?? '$pdfId.pdf',
        },
      );
    } catch (_) {}
  }

  Future<void> _handleIncomingFileOffer(FileOffer offer) async {
    final isHtml = offer.metadata['kind']?.toString() == 'html' ||
        offer.name.toLowerCase().endsWith('.html') ||
        offer.name.toLowerCase().endsWith('.htm');
    if (isHtml) {
      await _handleIncomingHtmlFileOffer(offer);
      return;
    }
    final pdfId = offer.metadata['pdfId']?.toString() ??
        offer.name.replaceAll('.pdf', '');
    final fileName = offer.metadata['fileName']?.toString() ?? offer.name;
    try {
      final transfer = await offer.accept();
      final sub = transfer.progress.listen((p) {
        _pdfReceiveProgress = p.fraction;
        notifyListeners();
      });
      final bytes = await transfer.readAll();
      await sub.cancel();

      final file = await _pdfFileForId(pdfId);
      await file.writeAsBytes(bytes, flush: true);

      final existing = HiveHelper.getSavedPdf(pdfId);
      await HiveHelper.savePdf(
        SavedPdfModel(
          id: pdfId,
          fileName: fileName,
          filePath: file.path,
          fileSize: bytes.length,
          savedAt: DateTime.now(),
          saveAnnotations: existing?.saveAnnotations ?? false,
          strokesJson: existing?.strokesJson ?? '[]',
        ),
      );

      if (_activePdfId == pdfId || _activePdfId == null) {
        _activePdfId = pdfId;
        _activePdfName = fileName;
        _activePdfPath = file.path;
        _activePdfSize = bytes.length;
        _isReceivingPdf = false;
        _pdfReceiveProgress = 1;
        _isPdfOpen = true;
        notifyListeners();
      }
    } catch (_) {
      _isReceivingPdf = false;
      notifyListeners();
    }
  }

  Future<void> closePdfBoard() async {
    _isPdfOpen = false;
    _isFullScreen = false;
    notifyListeners();
    if (isHost) {
      await _extension?.broadcast({
        't': 'pdf_state',
        'open': false,
        'pdfId': _activePdfId,
        'name': _activePdfName,
        'page': _pdfPage,
      });
    }
  }

  Future<void> setPdfPage(int page) async {
    if (page < 1) return;
    _pdfPage = page;
    notifyListeners();
    if (isHost) {
      await _extension?.broadcast({
        't': 'pdf_state',
        'open': true,
        'pdfId': _activePdfId,
        'name': _activePdfName,
        'page': _pdfPage,
      });
    }
  }

  bool canRedoPdfOnPage(int page) => _pdfRedoStrokes.any((s) => s.page == page);

  Future<void> addPdfStroke(MushafStroke stroke) async {
    final pdfId = _activePdfId;
    if (pdfId == null) return;
    _pdfRedoStrokes.removeWhere((s) => s.page == stroke.page);
    _pdfStrokes.add(stroke);
    notifyListeners();
    await _persistPdfAnnotationsIfEnabled();
    await _extension?.broadcast({
      't': 'pdf_stroke',
      'pdfId': pdfId,
      'stroke': stroke.toJson(),
    });
  }

  Future<void> erasePdfStroke(String strokeId) async {
    final pdfId = _activePdfId;
    if (pdfId == null) return;
    _pdfStrokes.removeWhere((s) => s.id == strokeId);
    notifyListeners();
    await _persistPdfAnnotationsIfEnabled();
    await _extension?.broadcast({
      't': 'pdf_erase',
      'pdfId': pdfId,
      'strokeId': strokeId,
    });
  }

  Future<void> undoLastPdfStroke(int page) async {
    final pdfId = _activePdfId;
    if (pdfId == null) return;
    final idx = _pdfStrokes.lastIndexWhere((s) => s.page == page);
    if (idx < 0) return;
    final removed = _pdfStrokes.removeAt(idx);
    _pdfRedoStrokes.add(removed);
    notifyListeners();
    await _persistPdfAnnotationsIfEnabled();
    await _extension?.broadcast({
      't': 'pdf_erase',
      'pdfId': pdfId,
      'strokeId': removed.id,
    });
  }

  Future<void> redoLastPdfStroke(int page) async {
    final pdfId = _activePdfId;
    if (pdfId == null) return;
    final idx = _pdfRedoStrokes.lastIndexWhere((s) => s.page == page);
    if (idx < 0) return;
    final restored = _pdfRedoStrokes.removeAt(idx);
    _pdfStrokes.add(restored);
    notifyListeners();
    await _persistPdfAnnotationsIfEnabled();
    await _extension?.broadcast({
      't': 'pdf_stroke',
      'pdfId': pdfId,
      'stroke': restored.toJson(),
    });
  }

  Future<void> clearPdfPage(int page) async {
    final pdfId = _activePdfId;
    if (pdfId == null) return;
    _pdfStrokes.removeWhere((s) => s.page == page);
    _pdfRedoStrokes.removeWhere((s) => s.page == page);
    notifyListeners();
    await _persistPdfAnnotationsIfEnabled();
    await _extension?.broadcast({
      't': 'pdf_clear',
      'pdfId': pdfId,
      'page': page,
    });
  }

  Future<void> toggleSavePdfAnnotations() async {
    _savePdfAnnotations = !_savePdfAnnotations;
    notifyListeners();
    final pdfId = _activePdfId;
    if (pdfId == null) return;
    final existing = HiveHelper.getSavedPdf(pdfId);
    if (existing == null) return;
    await HiveHelper.savePdf(
      existing.copyWith(
        saveAnnotations: _savePdfAnnotations,
        strokesJson: _savePdfAnnotations
            ? SavedPdfModel.encodeStrokes(_pdfStrokes)
            : '[]',
      ),
    );
  }

  Future<void> _persistPdfAnnotationsIfEnabled() async {
    if (!_savePdfAnnotations) return;
    final pdfId = _activePdfId;
    if (pdfId == null) return;
    final existing = HiveHelper.getSavedPdf(pdfId);
    if (existing == null) return;
    await HiveHelper.savePdf(
      existing.copyWith(
        saveAnnotations: true,
        strokesJson: SavedPdfModel.encodeStrokes(_pdfStrokes),
      ),
    );
  }

  Future<bool> shareSavedPdf(SavedPdfModel pdf) async {
    final file = File(pdf.filePath);
    if (!await file.exists()) return false;
    final bytes = await file.readAsBytes();
    if (bytes.isEmpty) return false;

    _savePdfAnnotations = pdf.saveAnnotations;
    _pdfStrokes
      ..clear()
      ..addAll(pdf.decodeStrokes());
    _pdfRedoStrokes.clear();

    await HiveHelper.savePdf(pdf.copyWith(savedAt: DateTime.now()));

    _activePdfId = pdf.id;
    _activePdfName = pdf.fileName;
    _activePdfPath = pdf.filePath;
    _activePdfSize = bytes.length;
    _activePdfBytes = bytes;
    _pdfPage = 1;
    _isReceivingPdf = false;
    _openedFromLocalCache = true;
    _isOpen = false;
    _isRecitationStageOpen = false;
    _isHtmlOpen = false;
    _isPdfOpen = true;
    notifyListeners();

    await _extension?.broadcast({
      't': 'pdf_offer',
      'pdfId': pdf.id,
      'name': pdf.fileName,
      'size': bytes.length,
      'page': _pdfPage,
    });
    return true;
  }

  Future<Directory> _htmlCacheDir() async {
    final docs = await getApplicationDocumentsDirectory();
    final dir = Directory('${docs.path}${Platform.pathSeparator}saved_htmls');
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    return dir;
  }

  Future<File> _htmlFileForId(String htmlId) async {
    final dir = await _htmlCacheDir();
    return File('${dir.path}${Platform.pathSeparator}$htmlId.html');
  }

  Future<bool> shareHtmlFromPicker() async {
    final files = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: const ['html', 'htm'],
    );
    if (files.isEmpty) return false;
    final picked = files.first;
    final path = picked.path;
    if (path == null || path.isEmpty) return false;
    final bytes = await File(path).readAsBytes();
    if (bytes.isEmpty) return false;

    final htmlId = sha256.convert(bytes).toString().substring(0, 16);
    final fileName = picked.name.isNotEmpty ? picked.name : '$htmlId.html';
    final cachedFile = await _htmlFileForId(htmlId);
    if (!await cachedFile.exists() || await cachedFile.length() != bytes.length) {
      await cachedFile.writeAsBytes(bytes, flush: true);
    }

    final saved = SavedHtmlModel(
      id: htmlId,
      fileName: fileName,
      filePath: cachedFile.path,
      fileSize: bytes.length,
      savedAt: DateTime.now(),
    );
    await HiveHelper.saveHtml(saved);
    return _openAndBroadcastHtml(saved, bytes);
  }

  Future<bool> shareSavedHtml(SavedHtmlModel html) async {
    final file = File(html.filePath);
    if (!await file.exists()) return false;
    final bytes = await file.readAsBytes();
    if (bytes.isEmpty) return false;
    final updated = SavedHtmlModel(
      id: html.id,
      fileName: html.fileName,
      filePath: html.filePath,
      fileSize: bytes.length,
      savedAt: DateTime.now(),
    );
    await HiveHelper.saveHtml(updated);
    return _openAndBroadcastHtml(updated, bytes);
  }

  Future<bool> _openAndBroadcastHtml(
    SavedHtmlModel html,
    Uint8List bytes,
  ) async {
    _activeHtmlId = html.id;
    _activeHtmlName = html.fileName;
    _activeHtmlPath = html.filePath;
    _activeHtmlSize = bytes.length;
    _activeHtmlBytes = bytes;
    _isReceivingHtml = false;
    _isOpen = false;
    _isRecitationStageOpen = false;
    _isPdfOpen = false;
    _isHtmlOpen = true;
    notifyListeners();

    await _extension?.broadcast({
      't': 'html_offer',
      'htmlId': html.id,
      'name': html.fileName,
      'size': bytes.length,
    });
    return true;
  }

  Future<void> _handleHtmlOffer({
    required String senderId,
    required String htmlId,
    required String name,
    required int size,
  }) async {
    _activeHtmlId = htmlId;
    _activeHtmlName = name;
    _activeHtmlSize = size;
    _isOpen = false;
    _isRecitationStageOpen = false;
    _isPdfOpen = false;
    _isHtmlOpen = true;

    final cachedFile = await _htmlFileForId(htmlId);
    final exists = await cachedFile.exists();
    final matchesSize = exists && (size == 0 || await cachedFile.length() == size);

    if (matchesSize) {
      _activeHtmlPath = cachedFile.path;
      _isReceivingHtml = false;
      if (HiveHelper.getSavedHtml(htmlId) == null) {
        await HiveHelper.saveHtml(
          SavedHtmlModel(
            id: htmlId,
            fileName: name,
            filePath: cachedFile.path,
            fileSize: await cachedFile.length(),
            savedAt: DateTime.now(),
          ),
        );
      }
      notifyListeners();
      return;
    }

    _activeHtmlPath = null;
    _isReceivingHtml = true;
    _htmlReceiveProgress = 0;
    notifyListeners();
    await _extension?.sendToPeer(senderId, {'t': 'html_need', 'htmlId': htmlId});
  }

  Future<void> _handleHtmlNeed(String peerId, String htmlId) async {
    final room = _p2pRoom;
    if (room == null) return;
    Uint8List? bytes = (_activeHtmlId == htmlId) ? _activeHtmlBytes : null;
    if (bytes == null) {
      final file = await _htmlFileForId(htmlId);
      if (!await file.exists()) return;
      bytes = await file.readAsBytes();
    }
    try {
      await room.sendFileBytes(
        to: peerId,
        name: '$htmlId.html',
        bytes: bytes,
        mimeType: 'text/html',
        metadata: {
          'kind': 'html',
          'htmlId': htmlId,
          'fileName': _activeHtmlName ?? '$htmlId.html',
        },
      );
    } catch (_) {}
  }

  Future<void> _handleIncomingHtmlFileOffer(FileOffer offer) async {
    final htmlId = offer.metadata['htmlId']?.toString() ??
        offer.name.replaceAll(RegExp(r'\.(html|htm)$', caseSensitive: false), '');
    final fileName = offer.metadata['fileName']?.toString() ?? offer.name;
    try {
      final transfer = await offer.accept();
      final sub = transfer.progress.listen((p) {
        _htmlReceiveProgress = p.fraction;
        notifyListeners();
      });
      final bytes = await transfer.readAll();
      await sub.cancel();

      final file = await _htmlFileForId(htmlId);
      await file.writeAsBytes(bytes, flush: true);

      await HiveHelper.saveHtml(
        SavedHtmlModel(
          id: htmlId,
          fileName: fileName,
          filePath: file.path,
          fileSize: bytes.length,
          savedAt: DateTime.now(),
        ),
      );

      if (_activeHtmlId == htmlId || _activeHtmlId == null) {
        _activeHtmlId = htmlId;
        _activeHtmlName = fileName;
        _activeHtmlPath = file.path;
        _activeHtmlSize = bytes.length;
        _isReceivingHtml = false;
        _htmlReceiveProgress = 1;
        _isHtmlOpen = true;
        notifyListeners();
      }
    } catch (_) {
      _isReceivingHtml = false;
      notifyListeners();
    }
  }

  Future<void> closeHtmlBoard() async {
    _isHtmlOpen = false;
    _isFullScreen = false;
    notifyListeners();
    if (isHost) {
      await _extension?.broadcast({'t': 'html_state', 'open': false});
    }
  }

  Future<void> sendHtmlDomEvent(Map<String, dynamic> event) async {
    final htmlId = _activeHtmlId;
    if (htmlId == null) return;
    await _extension?.broadcast({
      't': 'html_dom_event',
      'htmlId': htmlId,
      'event': event,
    });
  }

  Future<void> deleteSavedPdfFromLibrary(SavedPdfModel pdf) async {
    await HiveHelper.deleteSavedPdf(pdf.id);
    try {
      final f = File(pdf.filePath);
      if (await f.exists()) await f.delete();
    } catch (_) {}
    notifyListeners();
  }

  Future<void> deleteSavedHtmlFromLibrary(SavedHtmlModel html) async {
    await HiveHelper.deleteSavedHtml(html.id);
    try {
      final f = File(html.filePath);
      if (await f.exists()) await f.delete();
    } catch (_) {}
    notifyListeners();
  }

  @override
  void dispose() {
    unawaited(_roomEventsSub?.cancel());
    unawaited(_htmlDomEvents.close());
    unawaited(_handleRemoteRecitationStop());
    _room?.removeListener(notifyListeners);
    super.dispose();
  }
}
