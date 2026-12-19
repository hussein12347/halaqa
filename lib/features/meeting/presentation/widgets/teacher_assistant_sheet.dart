import 'package:flutter/material.dart';
import 'package:halaqa/core/helpers/hive_helper.dart';
import 'package:halaqa/core/helpers/show_message.dart';
import 'package:halaqa/core/theme/theme.dart';
import 'package:halaqa/features/meeting/data/models/saved_html_model.dart';
import 'package:halaqa/features/meeting/data/models/saved_pdf_model.dart';
import 'package:halaqa/features/meeting/presentation/manger/quran_meeting_feature.dart';
import 'package:halaqa/features/meeting/presentation/widgets/meeting_board_navigation_dialogs.dart';
import 'package:halaqa/features/quran/data/models/tasmee_error_model.dart';
import 'package:halaqa/features/quran/data/services/quran_tasmee_service.dart';
import 'package:halaqa/features/quran/presentation/views/widgets/quran_page_view/ayah_note_dialog.dart';
import 'package:halaqa/features/quran/presentation/views/widgets/quran_page_view/tasmee_active_bar.dart';
import 'package:halaqa/features/quran/presentation/views/widgets/quran_page_view/tasmee_config_dialog.dart';
import 'package:halaqa/features/quran/presentation/views/widgets/quran_page_view/tasmee_word_error_dialog.dart';
import 'package:halaqa/generated/l10n.dart';
import 'package:qcf_quran_plus/qcf_quran_plus.dart';

/// Frosted-glass Teacher Assistant menu matching `halaqa`'s glass theme:
/// 1) Student Recitation Tracker & Notes (live remote/local Tasmee' + bookmarks)
/// 2) Live Interactive Mushaf Board (Pen, Highlighter, Eraser synced to all)
Future<void> showTeacherAssistantMenu(
  BuildContext context,
  QuranMeetingFeature feature,
) async {
  final choice = await showModalBottomSheet<String>(
    context: context,
    backgroundColor: Colors.transparent,
    isScrollControlled: true,
    showDragHandle: false,
    builder: (ctx) {
      final l10n = S.of(ctx);
      final theme = Theme.of(ctx);
      final scheme = theme.colorScheme;

      return SafeArea(
        child: Align(
          alignment: Alignment.bottomCenter,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: 540,
              maxHeight: MediaQuery.sizeOf(ctx).height * 0.84,
            ),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: GlassSurface(
                radius: 26,
                blurSigma: 12,
                tintOpacity: 1.38,
                useGradient: false,
                padding: const EdgeInsets.all(16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 38,
                          height: 38,
                          decoration: AppGlassStyle.pillDecoration(
                            ctx,
                            active: true,
                            radius: 12,
                          ),
                          child: Icon(
                            Icons.menu_book_rounded,
                            color: scheme.primary,
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                l10n.teacherToolsTitle,
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              Text(
                                l10n.teacherToolsSubtitle,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: scheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          onPressed: () => Navigator.pop(ctx),
                          icon: const Icon(Icons.close_rounded, size: 20),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Flexible(
                      child: SingleChildScrollView(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            _AssistantOptionTile(
                              icon: Icons.mic_rounded,
                              accentColor: scheme.primary,
                              title: l10n.teacherRecitationTool,
                              subtitle: l10n.teacherRecitationToolDesc,
                              onTap: () => Navigator.pop(ctx, 'recitation'),
                            ),
                            const SizedBox(height: 8),
                            _AssistantOptionTile(
                              icon: Icons.draw_rounded,
                              accentColor: const Color(0xFFF59E0B),
                              title: l10n.interactiveMushafTool,
                              subtitle: l10n.interactiveMushafToolDesc,
                              onTap: () => Navigator.pop(ctx, 'board'),
                            ),
                            const SizedBox(height: 8),
                            _AssistantOptionTile(
                              icon: Icons.picture_as_pdf_rounded,
                              accentColor: const Color(0xFF10B981),
                              title: l10n.sharePdfTool,
                              subtitle: l10n.sharePdfToolDesc,
                              onTap: () => Navigator.pop(ctx, 'pdf'),
                            ),
                            const SizedBox(height: 8),
                            _AssistantOptionTile(
                              icon: Icons.language_rounded,
                              accentColor: const Color(0xFF3B82F6),
                              title: l10n.shareHtmlTool,
                              subtitle: l10n.shareHtmlToolDesc,
                              onTap: () => Navigator.pop(ctx, 'html'),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    },
  );

  if (!context.mounted || choice == null) return;
  if (choice == 'board') {
    feature.setRecitationStageOpen(false);
    await feature.setInteractiveMushaf(
      isOpen: true,
      page: feature.mushafPage,
    );
  } else if (choice == 'recitation') {
    feature.setRecitationStageOpen(true);
  } else if (choice == 'pdf') {
    final saved = HiveHelper.getAllSavedPdfs();
    if (saved.isEmpty) {
      await feature.sharePdfFromPicker();
    } else if (context.mounted) {
      await _showQuickReuseSheet<SavedPdfModel>(
        context,
        icon: Icons.picture_as_pdf_rounded,
        accentColor: const Color(0xFF10B981),
        loadItems: HiveHelper.getAllSavedPdfs,
        nameOf: (p) => p.fileName,
        sizeOf: (p) => p.fileSize,
        onPickNew: feature.sharePdfFromPicker,
        onOpenSaved: feature.shareSavedPdf,
        onDeleteSaved: feature.deleteSavedPdfFromLibrary,
      );
    }
  } else if (choice == 'html') {
    final saved = HiveHelper.getAllSavedHtmls();
    if (saved.isEmpty) {
      await feature.shareHtmlFromPicker();
    } else if (context.mounted) {
      await _showQuickReuseSheet<SavedHtmlModel>(
        context,
        icon: Icons.language_rounded,
        accentColor: const Color(0xFF3B82F6),
        loadItems: HiveHelper.getAllSavedHtmls,
        nameOf: (h) => h.fileName,
        sizeOf: (h) => h.fileSize,
        onPickNew: feature.shareHtmlFromPicker,
        onOpenSaved: feature.shareSavedHtml,
        onDeleteSaved: feature.deleteSavedHtmlFromLibrary,
      );
    }
  }
}

Future<void> _showQuickReuseSheet<T>(
  BuildContext context, {
  required IconData icon,
  required Color accentColor,
  required List<T> Function() loadItems,
  required String Function(T) nameOf,
  required int Function(T) sizeOf,
  required Future<bool> Function() onPickNew,
  required Future<bool> Function(T) onOpenSaved,
  required Future<void> Function(T) onDeleteSaved,
}) async {
  String formatBytes(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }

  await showModalBottomSheet<void>(
    context: context,
    backgroundColor: Colors.transparent,
    isScrollControlled: true,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setSheetState) {
        final l10n = S.of(ctx);
        final theme = Theme.of(ctx);
        final items = loadItems();
        return SafeArea(
          child: Align(
            alignment: Alignment.bottomCenter,
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: 540,
                maxHeight: MediaQuery.sizeOf(ctx).height * 0.72,
              ),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: GlassSurface(
                  radius: 26,
                  blurSigma: 12,
                  tintOpacity: 1.38,
                  useGradient: false,
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              color: accentColor.withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(11),
                            ),
                            child: Icon(icon, color: accentColor, size: 19),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              l10n.savedFilesQuickReuseTitle,
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          FilledButton.icon(
                            style: FilledButton.styleFrom(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 8,
                              ),
                            ),
                            onPressed: () async {
                              Navigator.pop(ctx);
                              await onPickNew();
                            },
                            icon: const Icon(Icons.add_rounded, size: 17),
                            label: Text(l10n.pickNewFileAction),
                          ),
                          const SizedBox(width: 4),
                          IconButton(
                            onPressed: () => Navigator.pop(ctx),
                            icon: const Icon(Icons.close_rounded, size: 20),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Flexible(
                        child: ListView.separated(
                          shrinkWrap: true,
                          itemCount: items.length,
                          separatorBuilder: (_, _) =>
                              const SizedBox(height: 8),
                          itemBuilder: (_, i) {
                            final item = items[i];
                            return GlassSurface(
                              radius: 16,
                              blurSigma: 8,
                              tintOpacity: 1.15,
                              useGradient: false,
                              withShadow: false,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 9,
                              ),
                              child: Row(
                                children: [
                                  Icon(icon, color: accentColor, size: 22),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          nameOf(item),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w700,
                                            fontSize: 13.5,
                                          ),
                                        ),
                                        Text(
                                          formatBytes(sizeOf(item)),
                                          style: TextStyle(
                                            fontSize: 11,
                                            color: theme.colorScheme.onSurface
                                                .withValues(alpha: 0.6),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  FilledButton.tonal(
                                    style: FilledButton.styleFrom(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                        vertical: 6,
                                      ),
                                      minimumSize: Size.zero,
                                      tapTargetSize:
                                          MaterialTapTargetSize.shrinkWrap,
                                    ),
                                    onPressed: () async {
                                      Navigator.pop(ctx);
                                      await onOpenSaved(item);
                                    },
                                    child: Text(l10n.openPdfAction),
                                  ),
                                  IconButton(
                                    onPressed: () async {
                                      await onDeleteSaved(item);
                                      if (loadItems().isEmpty && ctx.mounted) {
                                        Navigator.pop(ctx);
                                      } else {
                                        setSheetState(() {});
                                      }
                                    },
                                    icon: const Icon(
                                      Icons.delete_outline_rounded,
                                      size: 20,
                                      color: Color(0xFFDC2626),
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    ),
  );
}

class _AssistantOptionTile extends StatelessWidget {
  const _AssistantOptionTile({
    required this.icon,
    required this.accentColor,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final Color accentColor;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: AppGlassStyle.pillDecoration(
          context,
          active: true,
          accentColor: accentColor,
          radius: 18,
        ),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: accentColor.withValues(alpha: 0.16),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: accentColor, size: 22),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.chevron_right_rounded,
              color: scheme.onSurfaceVariant,
            ),
          ],
        ),
      ),
    );
  }
}

/// Full-stage Student Recitation & Notes board inside `MeetingRoomView`.
class TeacherRecitationBoard extends StatefulWidget {
  const TeacherRecitationBoard({super.key, required this.feature});

  final QuranMeetingFeature feature;

  @override
  State<TeacherRecitationBoard> createState() => _TeacherRecitationBoardState();
}

class _TeacherRecitationBoardState extends State<TeacherRecitationBoard> {
  static const String _localTargetId = '__local__';
  late final PageController _pageController;
  int _currentPage = 1;
  String _selectedTargetId = _localTargetId;

  @override
  void initState() {
    super.initState();
    _currentPage = widget.feature.mushafPage;
    _pageController = PageController(
      initialPage: (_currentPage - 1).clamp(0, totalPagesCount - 1),
    );
    final peers = widget.feature.participants.where((p) => !p.isSelf).toList();
    if (peers.isNotEmpty) {
      _selectedTargetId = peers.first.id;
      widget.feature.requestStudentNotes(_selectedTargetId);
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _startTasmee() async {
    final config = await TasmeeConfigDialog.show(
      context,
      currentPageNumber: _currentPage,
    );
    if (config == null) return;

    if (_selectedTargetId == _localTargetId) {
      await QuranTasmeeService.instance.startTasmee(
        startSurah: config.startSurah,
        startAyah: config.startAyah,
        endSurah: config.endSurah,
        endAyah: config.endAyah,
        hideWords: config.hideWords,
        tajweedCheck: config.tajweedCheck,
      );
    } else {
      await widget.feature.startStudentRecitation(
        _selectedTargetId,
        startSurah: config.startSurah,
        startAyah: config.startAyah,
        endSurah: config.endSurah,
        endAyah: config.endAyah,
        hideWords: config.hideWords,
        tajweedCheck: config.tajweedCheck,
      );
    }
  }

  Future<void> _handleAyahLongPress(int surah, int verse) async {
    final existing = _selectedTargetId == _localTargetId
        ? HiveHelper.getNotesForAyah(surah, verse).firstOrNull
        : widget.feature
            .notesForStudent(_selectedTargetId)
            .where((n) => n.surah == surah && n.verse == verse)
            .firstOrNull;

    final result = await AyahNoteDialog.show(
      context,
      surah: surah,
      verse: verse,
      existingNote: existing,
    );
    if (!mounted || result == null) return;

    if (result is AyahNoteSaved) {
      final note = result.note;
      if (_selectedTargetId == _localTargetId) {
        await HiveHelper.addNote(note);
      } else {
        await widget.feature.sendNoteToStudent(_selectedTargetId, note);
        if (mounted) ShowMessage.success(S.of(context).studentNoteSent);
      }
    } else if (result is AyahNoteDeleted && existing != null) {
      if (_selectedTargetId == _localTargetId) {
        await HiveHelper.deleteNote(existing.id);
      } else {
        await widget.feature.deleteNoteOnStudent(
          _selectedTargetId,
          existing.id,
        );
      }
    }
  }

  Future<void> _handleWordTap({
    required bool isLocal,
    required int surah,
    required int verse,
    required int wordIndex,
    required String word,
    required TasmeeMistakeItem? mistake,
    required TasmeeErrorModel? existingError,
  }) async {
    if (mistake != null) {
      await TasmeeWordErrorDialog.showFromMistake(
        context,
        mistake: mistake,
      );
      return;
    }

    final l10n = S.of(context);
    final detailsController = TextEditingController(
      text: existingError?.detailsText ?? '',
    );
    final action = await showDialog<String>(
      context: context,
      builder: (ctx) {
        final isDark = Theme.of(ctx).brightness == Brightness.dark;
        return Dialog(
          backgroundColor: Colors.transparent,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 360),
            child: GlassSurface(
              radius: 24,
              blurSigma: 12,
              tintOpacity: isDark ? 0.8 : 1.25,
              useGradient: false,
              padding: const EdgeInsets.all(18),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.error_outline_rounded,
                        color: Color(0xFFEF4444),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          l10n.wordErrorDialogTitle,
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 15,
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.pop(ctx),
                        icon: const Icon(Icons.close_rounded, size: 18),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Center(
                    child: Text(
                      word,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFFEF4444),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: detailsController,
                    maxLines: 2,
                    decoration: InputDecoration(
                      hintText: l10n.errorDetailsLabel,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      if (existingError != null) ...[
                        Expanded(
                          child: OutlinedButton(
                            style: OutlinedButton.styleFrom(
                              foregroundColor: const Color(0xFFDC2626),
                            ),
                            onPressed: () => Navigator.pop(ctx, 'delete'),
                            child: Text(l10n.errorDeletedMessage),
                          ),
                        ),
                        const SizedBox(width: 8),
                      ],
                      Expanded(
                        child: FilledButton(
                          onPressed: () => Navigator.pop(ctx, 'save'),
                          child: Text(l10n.saveErrorAction),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
    final details = detailsController.text.trim();
    detailsController.dispose();
    if (!mounted || action == null) return;

    final errorId = TasmeeWordErrorDialog.errorId(surah, verse, wordIndex);
    if (action == 'delete' && existingError != null) {
      if (isLocal) {
        await HiveHelper.deleteError(errorId);
      } else {
        await widget.feature.deleteErrorOnStudent(_selectedTargetId, errorId);
      }
      setState(() {});
      return;
    }

    if (action == 'save') {
      final error = TasmeeErrorModel(
        id: errorId,
        surah: surah,
        verse: verse,
        wordIndex: wordIndex,
        wordText: word,
        errorLabel: l10n.wordErrorDialogTitle,
        color: const Color(0xFFEF4444).toARGB32(),
        expectedText: word,
        detailsText: details.isEmpty ? null : details,
      );
      if (isLocal) {
        await HiveHelper.addError(error);
      } else {
        await widget.feature.sendErrorToStudent(_selectedTargetId, error);
      }
      if (mounted) {
        ShowMessage.success(l10n.errorSavedMessage);
        setState(() {});
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = S.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: ColoredBox(
        color: isDark ? const Color(0xFF0E1116) : const Color(0xFFFAF6EE),
        child: ListenableBuilder(
            listenable: Listenable.merge([
              widget.feature,
              QuranTasmeeService.instance,
            ]),
            builder: (context, _) {
              final peers = widget.feature.participants
                  .where((p) => !p.isSelf)
                  .toList();
              if (_selectedTargetId != _localTargetId &&
                  !peers.any((p) => p.id == _selectedTargetId)) {
                _selectedTargetId = _localTargetId;
              }

              final isLocal = _selectedTargetId == _localTargetId;
              final localTasmee = QuranTasmeeService.instance;
              final remoteState = isLocal
                  ? null
                  : widget.feature.recitationForStudent(_selectedTargetId);
              final isRemoteActive =
                  remoteState != null &&
                  (remoteState.isListening || remoteState.isInitializing);

              final notes = isLocal
                  ? HiveHelper.getAllNotes()
                  : widget.feature.notesForStudent(_selectedTargetId);

              final highlights = notes
                  .map(
                    (n) => HighlightVerse(
                      surah: n.surah,
                      verseNumber: n.verse,
                      page: getPageNumber(n.surah, n.verse),
                      color: Color(n.color).withValues(alpha: 0.28),
                    ),
                  )
                  .toList();

              final savedErrors = isLocal
                  ? HiveHelper.getAllErrors()
                  : widget.feature.errorsForStudent(_selectedTargetId);

              final manualWordHighlights = savedErrors
                  .where((e) => getPageNumber(e.surah, e.verse) == _currentPage)
                  .map(
                    (e) => WordHighlight(
                      surah: e.surah,
                      verseNumber: e.verse,
                      wordIndex: e.wordIndex,
                      backgroundColor: Color(e.color).withValues(alpha: 0.36),
                    ),
                  )
                  .toList();

              final wordHighlights = <WordHighlight>[
                ...manualWordHighlights,
                ...(isLocal
                    ? localTasmee.buildWordHighlightsForPage(_currentPage)
                    : (remoteState?.highlights ?? const <WordHighlight>[])),
              ];

              return Stack(
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 58),
                    child: QuranPageView(
                      pageController: _pageController,
                      isDarkMode: isDark,
                      isTajweed: false,
                      highlights: highlights,
                      wordHighlights: wordHighlights,
                      onPageChanged: (page) =>
                          setState(() => _currentPage = page),
                      onLongPress: (surah, verse, _) =>
                          _handleAyahLongPress(surah, verse),
                      onWordTap: (surah, verse, wordIndex, word) {
                        final mistake = isLocal
                            ? localTasmee.getEvaluatedWordError(
                                surah,
                                verse,
                                wordIndex,
                              )
                            : remoteState?.mistakeForWord(
                                surah,
                                verse,
                                wordIndex,
                              );
                        final errId = TasmeeWordErrorDialog.errorId(
                          surah,
                          verse,
                          wordIndex,
                        );
                        final existingError = savedErrors
                            .where((e) => e.id == errId)
                            .firstOrNull;
                        _handleWordTap(
                          isLocal: isLocal,
                          surah: surah,
                          verse: verse,
                          wordIndex: wordIndex,
                          word: word,
                          mistake: mistake,
                          existingError: existingError,
                        );
                      },
                    ),
                  ),
                  Positioned(
                    top: 10,
                    left: 12,
                    right: 12,
                    child: Center(
                      child: GlassSurface(
                        radius: 24,
                        blurSigma: 8,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        child: Wrap(
                          spacing: 8,
                          runSpacing: 6,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            ChoiceChip(
                              label: Text(l10n.selfPracticeLabel),
                              selected: _selectedTargetId == _localTargetId,
                              onSelected: (_) => setState(
                                () => _selectedTargetId = _localTargetId,
                              ),
                            ),
                              for (final p in peers)
                              ChoiceChip(
                                label: Text(p.displayName ?? l10n.guestBadge),
                                selected: _selectedTargetId == p.id,
                                onSelected: (_) {
                                  setState(() => _selectedTargetId = p.id);
                                  widget.feature.requestStudentNotes(p.id);
                                },
                              ),
                            IconButton(
                              visualDensity: VisualDensity.compact,
                              onPressed: _currentPage > 1 &&
                                      _pageController.hasClients
                                  ? () => _pageController
                                      .jumpToPage((_currentPage - 2).clamp(0, 603))
                                  : null,
                              icon: const Icon(
                                Icons.chevron_left_rounded,
                                size: 20,
                              ),
                            ),
                            InkWell(
                              borderRadius: BorderRadius.circular(14),
                              onTap: () async {
                                final picked = await showGoToPageDialog(
                                  context,
                                  currentPage: _currentPage,
                                  maxPage: totalPagesCount,
                                );
                                if (picked != null &&
                                    _pageController.hasClients) {
                                  _pageController.jumpToPage(picked - 1);
                                }
                              },
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 5,
                                ),
                                decoration: AppGlassStyle.pillDecoration(
                                  context,
                                  active: true,
                                  radius: 14,
                                ),
                                child: Text(
                                  l10n.quranPageLabel(_currentPage),
                                  style: theme.textTheme.labelMedium?.copyWith(
                                    color: scheme.primary,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                            ),
                            IconButton(
                              visualDensity: VisualDensity.compact,
                              onPressed: _currentPage < totalPagesCount &&
                                      _pageController.hasClients
                                  ? () => _pageController
                                      .jumpToPage(_currentPage.clamp(0, 603))
                                  : null,
                              icon: const Icon(
                                Icons.chevron_right_rounded,
                                size: 20,
                              ),
                            ),
                            IconButton(
                              visualDensity: VisualDensity.compact,
                              tooltip: l10n.quranKareemTitle,
                              onPressed: () async {
                                final picked =
                                    await showMeetingSurahIndexSheet(context);
                                if (picked != null &&
                                    _pageController.hasClients) {
                                  _pageController.jumpToPage(picked - 1);
                                }
                              },
                              icon: const Icon(
                                Icons.menu_book_rounded,
                                size: 20,
                              ),
                            ),
                            if (!isLocal && !isRemoteActive)
                              FilledButton.icon(
                                style: FilledButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 8,
                                  ),
                                ),
                                onPressed: _startTasmee,
                                icon: const Icon(Icons.mic_rounded, size: 17),
                                label: Text(l10n.startTasmeeNow),
                              )
                            else if (!isLocal && isRemoteActive)
                              FilledButton.tonalIcon(
                                onPressed: () => widget.feature
                                    .stopStudentRecitation(_selectedTargetId),
                                icon: Icon(
                                  Icons.stop_rounded,
                                  color: scheme.error,
                                ),
                                label: Text(l10n.stopRecitation),
                              )
                            else if (isLocal && !localTasmee.isActive)
                              FilledButton.icon(
                                style: FilledButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 8,
                                  ),
                                ),
                                onPressed: _startTasmee,
                                icon: const Icon(Icons.mic_rounded, size: 17),
                                label: Text(l10n.startTasmeeNow),
                              ),
                            IconButton(
                              visualDensity: VisualDensity.compact,
                              tooltip: l10n.fullscreenAction,
                              onPressed: widget.feature.toggleMushafFullScreen,
                              icon: Icon(
                                widget.feature.isMushafFullScreen
                                    ? Icons.fullscreen_exit_rounded
                                    : Icons.fullscreen_rounded,
                                size: 20,
                              ),
                            ),
                            IconButton(
                              visualDensity: VisualDensity.compact,
                              tooltip: l10n.closeMushafAction,
                              onPressed: () =>
                                  widget.feature.setRecitationStageOpen(false),
                              icon: const Icon(Icons.close_rounded, size: 20),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  if (isLocal && localTasmee.isActive)
                    const Positioned(
                      bottom: 12,
                      left: 12,
                      right: 12,
                      child: TasmeeActiveBar(),
                    ),
                ],
              );
            },
          ),
        ),
      );
  }
}
