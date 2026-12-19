import 'dart:async';

import 'package:halaqa/features/meeting/data/models/mushaf_stroke.dart';
import 'package:halaqa/features/quran/data/models/notes_model.dart';
import 'package:halaqa/features/quran/data/models/tasmee_error_model.dart';
import 'package:p2p_rooms/p2p_rooms.dart';

/// P2P [RoomExtension] that synchronizes:
/// 1. Teacher Mushaf notes (`note_upsert`, `note_delete`) -> saved on students.
/// 2. Live Interactive Mushaf explanation (`mushaf_state`, `draw_stroke`,
///    `draw_erase`, `draw_clear`) -> rendered live on all students' screens.
/// 3. Student live Tasmee' recitation (`recite_start`, `recite_stop`, `recite_sync`).
final class MeetingMushafExtension extends RoomExtension {
  MeetingMushafExtension({
    required this.isHost,
    required this.selfId,
    required this.onNoteUpsert,
    required this.onNoteDelete,
    required this.onStudentNotesRequested,
    required this.onStudentNotesReceived,
    required this.onBoardStateChanged,
    required this.onPeerTwoPageCapabilityChanged,
    required this.onPeerDisconnected,
    required this.onStrokeAdded,
    required this.onStrokeRemoved,
    required this.onPageCleared,
    required this.onSnapshotRequested,
    this.onRecitationStartRequested,
    this.onRecitationStopRequested,
    this.onRecitationClearRequested,
    this.onRecitationSyncReceived,
    this.onPdfOfferReceived,
    this.onPdfNeedReceived,
    this.onPdfStateChanged,
    this.onPdfStrokeAdded,
    this.onPdfStrokeRemoved,
    this.onPdfPageCleared,
    this.onHtmlOfferReceived,
    this.onHtmlNeedReceived,
    this.onHtmlStateChanged,
    this.onHtmlDomEventReceived,
    this.onErrorUpsert,
    this.onErrorDelete,
    this.onStudentErrorsRequested,
    this.onStudentErrorsReceived,
  });

  final bool isHost;
  final String selfId;
  final void Function(NotesModel note) onNoteUpsert;
  final void Function(String noteId) onNoteDelete;
  final List<NotesModel> Function() onStudentNotesRequested;
  final void Function(String studentId, List<NotesModel> notes)
      onStudentNotesReceived;
  final void Function({
    required bool isOpen,
    required int page,
    bool? twoPage,
  }) onBoardStateChanged;
  final void Function(String peerId, bool canTwoPage)
      onPeerTwoPageCapabilityChanged;
  final void Function(String peerId) onPeerDisconnected;
  final void Function(MushafStroke stroke) onStrokeAdded;
  final void Function(String strokeId) onStrokeRemoved;
  final void Function(int page) onPageCleared;
  final Map<String, dynamic> Function()? onSnapshotRequested;
  final void Function({
    required String teacherId,
    required int startSurah,
    required int startAyah,
    required int endSurah,
    required int endAyah,
    required bool hideWords,
    required bool tajweedCheck,
  })? onRecitationStartRequested;
  final void Function()? onRecitationStopRequested;
  final void Function()? onRecitationClearRequested;
  final void Function(String studentId, Map<String, dynamic> data)?
      onRecitationSyncReceived;
  final void Function({
    required String senderId,
    required String pdfId,
    required String name,
    required int size,
    required int page,
  })? onPdfOfferReceived;
  final void Function(String peerId, String pdfId)? onPdfNeedReceived;
  final void Function({
    required bool isOpen,
    String? pdfId,
    String? name,
    required int page,
  })? onPdfStateChanged;
  final void Function(String pdfId, MushafStroke stroke)? onPdfStrokeAdded;
  final void Function(String pdfId, String strokeId)? onPdfStrokeRemoved;
  final void Function(String pdfId, int page)? onPdfPageCleared;
  final void Function({
    required String senderId,
    required String htmlId,
    required String name,
    required int size,
  })? onHtmlOfferReceived;
  final void Function(String peerId, String htmlId)? onHtmlNeedReceived;
  final void Function({required bool isOpen})? onHtmlStateChanged;
  final void Function(String senderId, String htmlId, Map<String, dynamic> event)?
      onHtmlDomEventReceived;
  final void Function(TasmeeErrorModel error)? onErrorUpsert;
  final void Function(String errorId)? onErrorDelete;
  final List<TasmeeErrorModel> Function()? onStudentErrorsRequested;
  final void Function(String studentId, List<TasmeeErrorModel> errors)?
      onStudentErrorsReceived;

  ExtensionContext? _ctx;

  @override
  String get id => 'quran_meeting_mushaf';

  @override
  void attach(ExtensionContext context) {
    _ctx = context;
  }

  @override
  void onMessage(ExtensionMessage message) {
    final data = message.data;
    if (data is! Map) return;
    final payload = Map<String, dynamic>.from(data);

    switch (payload['t']?.toString()) {
      case 'note_upsert':
        final rawNote = payload['note'];
        if (rawNote is Map) {
          onNoteUpsert(
            NotesModel.fromJson(Map<String, dynamic>.from(rawNote)),
          );
        }
      case 'note_delete':
        final noteId = payload['noteId']?.toString();
        if (noteId != null && noteId.isNotEmpty) {
          onNoteDelete(noteId);
        }
      case 'notes_request':
        if (!isHost) {
          final notes = onStudentNotesRequested();
          unawaited(
            sendToPeer(message.senderId, {
              't': 'notes_sync',
              'notes': [for (final n in notes) n.toJson()],
            }),
          );
        }
      case 'notes_sync':
        if (isHost) {
          final rawNotes = payload['notes'];
          final parsed = <NotesModel>[];
          if (rawNotes is List) {
            for (final item in rawNotes) {
              if (item is Map) {
                parsed.add(
                  NotesModel.fromJson(Map<String, dynamic>.from(item)),
                );
              }
            }
          }
          onStudentNotesReceived(message.senderId, parsed);
        }
      case 'mushaf_state':
        final isOpen = payload['open'] == true;
        final page = (payload['page'] as num?)?.toInt() ?? 1;
        final twoPage = payload['twoPage'] is bool
            ? payload['twoPage'] as bool
            : null;
        onBoardStateChanged(isOpen: isOpen, page: page, twoPage: twoPage);
      case 'peer_caps':
        final canTwoPage = payload['twoPage'] == true;
        onPeerTwoPageCapabilityChanged(message.senderId, canTwoPage);
      case 'draw_stroke':
        final rawStroke = payload['stroke'];
        if (rawStroke is Map) {
          onStrokeAdded(
            MushafStroke.fromJson(Map<String, dynamic>.from(rawStroke)),
          );
        }
      case 'draw_erase':
        final strokeId = payload['strokeId']?.toString();
        if (strokeId != null && strokeId.isNotEmpty) {
          onStrokeRemoved(strokeId);
        }
      case 'draw_clear':
        final page = (payload['page'] as num?)?.toInt();
        if (page != null) onPageCleared(page);
      case 'snapshot_request':
        if (isHost && onSnapshotRequested != null) {
          unawaited(sendToPeer(message.senderId, onSnapshotRequested!()));
        }
      case 'snapshot_sync':
        if (!isHost) {
          final isOpen = payload['open'] == true;
          final page = (payload['page'] as num?)?.toInt() ?? 1;
          final twoPage = payload['twoPage'] is bool
              ? payload['twoPage'] as bool
              : null;
          onBoardStateChanged(isOpen: isOpen, page: page, twoPage: twoPage);
          final rawStrokes = payload['strokes'];
          if (rawStrokes is List) {
            for (final s in rawStrokes) {
              if (s is Map) {
                onStrokeAdded(
                  MushafStroke.fromJson(Map<String, dynamic>.from(s)),
                );
              }
            }
          }
          if (payload['pdfOpen'] == true) {
            final pdfId = payload['pdfId']?.toString();
            final pdfName = payload['pdfName']?.toString() ?? 'document.pdf';
            final pdfSize = (payload['pdfSize'] as num?)?.toInt() ?? 0;
            final pdfPage = (payload['pdfPage'] as num?)?.toInt() ?? 1;
            if (pdfId != null && pdfId.isNotEmpty) {
              onPdfOfferReceived?.call(
                senderId: message.senderId,
                pdfId: pdfId,
                name: pdfName,
                size: pdfSize,
                page: pdfPage,
              );
              final rawPdfStrokes = payload['pdfStrokes'];
              if (rawPdfStrokes is List) {
                for (final s in rawPdfStrokes) {
                  if (s is Map) {
                    onPdfStrokeAdded?.call(
                      pdfId,
                      MushafStroke.fromJson(Map<String, dynamic>.from(s)),
                    );
                  }
                }
              }
            }
          }
          if (payload['htmlOpen'] == true) {
            final htmlId = payload['htmlId']?.toString();
            final htmlName = payload['htmlName']?.toString() ?? 'page.html';
            final htmlSize = (payload['htmlSize'] as num?)?.toInt() ?? 0;
            if (htmlId != null && htmlId.isNotEmpty) {
              onHtmlOfferReceived?.call(
                senderId: message.senderId,
                htmlId: htmlId,
                name: htmlName,
                size: htmlSize,
              );
            }
          }
        }
      case 'recite_start':
        onRecitationStartRequested?.call(
          teacherId: message.senderId,
          startSurah: (payload['startSurah'] as num?)?.toInt() ?? 1,
          startAyah: (payload['startAyah'] as num?)?.toInt() ?? 1,
          endSurah: (payload['endSurah'] as num?)?.toInt() ?? 1,
          endAyah: (payload['endAyah'] as num?)?.toInt() ?? 7,
          hideWords: payload['hideWords'] == true,
          tajweedCheck: payload['tajweedCheck'] == true,
        );
      case 'recite_stop':
        onRecitationStopRequested?.call();
      case 'recite_clear':
        onRecitationClearRequested?.call();
      case 'recite_sync':
        onRecitationSyncReceived?.call(message.senderId, payload);
      case 'pdf_offer':
        final pdfId = payload['pdfId']?.toString();
        final name = payload['name']?.toString() ?? 'document.pdf';
        final size = (payload['size'] as num?)?.toInt() ?? 0;
        final page = (payload['page'] as num?)?.toInt() ?? 1;
        if (pdfId != null && pdfId.isNotEmpty) {
          onPdfOfferReceived?.call(
            senderId: message.senderId,
            pdfId: pdfId,
            name: name,
            size: size,
            page: page,
          );
        }
      case 'pdf_need':
        final pdfId = payload['pdfId']?.toString();
        if (isHost && pdfId != null && pdfId.isNotEmpty) {
          onPdfNeedReceived?.call(message.senderId, pdfId);
        }
      case 'pdf_state':
        onPdfStateChanged?.call(
          isOpen: payload['open'] == true,
          pdfId: payload['pdfId']?.toString(),
          name: payload['name']?.toString(),
          page: (payload['page'] as num?)?.toInt() ?? 1,
        );
      case 'pdf_stroke':
        final pdfId = payload['pdfId']?.toString();
        final rawStroke = payload['stroke'];
        if (pdfId != null && rawStroke is Map) {
          onPdfStrokeAdded?.call(
            pdfId,
            MushafStroke.fromJson(Map<String, dynamic>.from(rawStroke)),
          );
        }
      case 'pdf_erase':
        final pdfId = payload['pdfId']?.toString();
        final strokeId = payload['strokeId']?.toString();
        if (pdfId != null && strokeId != null && strokeId.isNotEmpty) {
          onPdfStrokeRemoved?.call(pdfId, strokeId);
        }
      case 'pdf_clear':
        final pdfId = payload['pdfId']?.toString();
        final page = (payload['page'] as num?)?.toInt();
        if (pdfId != null && page != null) {
          onPdfPageCleared?.call(pdfId, page);
        }
      case 'html_offer':
        final htmlId = payload['htmlId']?.toString();
        final name = payload['name']?.toString() ?? 'page.html';
        final size = (payload['size'] as num?)?.toInt() ?? 0;
        if (htmlId != null && htmlId.isNotEmpty) {
          onHtmlOfferReceived?.call(
            senderId: message.senderId,
            htmlId: htmlId,
            name: name,
            size: size,
          );
        }
      case 'html_need':
        final htmlId = payload['htmlId']?.toString();
        if (isHost && htmlId != null && htmlId.isNotEmpty) {
          onHtmlNeedReceived?.call(message.senderId, htmlId);
        }
      case 'html_state':
        onHtmlStateChanged?.call(isOpen: payload['open'] == true);
      case 'html_dom_event':
        final htmlId = payload['htmlId']?.toString();
        final rawEvent = payload['event'];
        if (htmlId != null && rawEvent is Map) {
          onHtmlDomEventReceived?.call(
            message.senderId,
            htmlId,
            Map<String, dynamic>.from(rawEvent),
          );
        }
      case 'error_upsert':
        final rawError = payload['error'];
        if (rawError is Map) {
          onErrorUpsert?.call(
            TasmeeErrorModel.fromJson(Map<String, dynamic>.from(rawError)),
          );
        }
      case 'error_delete':
        final errorId = payload['errorId']?.toString();
        if (errorId != null && errorId.isNotEmpty) {
          onErrorDelete?.call(errorId);
        }
      case 'errors_request':
        if (!isHost && onStudentErrorsRequested != null) {
          final errors = onStudentErrorsRequested!();
          unawaited(
            sendToPeer(message.senderId, {
              't': 'errors_sync',
              'errors': [for (final e in errors) e.toJson()],
            }),
          );
        }
      case 'errors_sync':
        if (isHost && onStudentErrorsReceived != null) {
          final rawErrors = payload['errors'];
          final parsed = <TasmeeErrorModel>[];
          if (rawErrors is List) {
            for (final item in rawErrors) {
              if (item is Map) {
                parsed.add(
                  TasmeeErrorModel.fromJson(Map<String, dynamic>.from(item)),
                );
              }
            }
          }
          onStudentErrorsReceived!(message.senderId, parsed);
        }
    }
  }

  void onPeerJoined(ParticipantInfo peer) {
    if (isHost && onSnapshotRequested != null) {
      try {
        unawaited(sendToPeer(peer.id, onSnapshotRequested!()));
      } catch (_) {}
    }
  }

  void onPeerLeft(ParticipantInfo peer) {
    onPeerDisconnected(peer.id);
  }

  @override
  void detach() {
    _ctx = null;
  }

  Future<void> broadcast(Map<String, dynamic> payload) async {
    final ctx = _ctx;
    if (ctx == null) return;
    try {
      await ctx.send(payload['t']?.toString() ?? 'msg', payload);
    } catch (_) {}
  }

  Future<void> sendToPeer(String peerId, Map<String, dynamic> payload) async {
    final ctx = _ctx;
    if (ctx == null) return;
    try {
      await ctx.send(payload['t']?.toString() ?? 'msg', payload, to: peerId);
    } catch (_) {}
  }
}
