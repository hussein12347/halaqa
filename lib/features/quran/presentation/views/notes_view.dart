import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:halaqa/core/helpers/hive_helper.dart';
import 'package:halaqa/core/helpers/show_message.dart';
import 'package:halaqa/features/quran/data/models/notes_model.dart';
import 'package:halaqa/features/quran/data/models/tasmee_error_model.dart';
import 'package:halaqa/features/quran/presentation/views/widgets/quran_page_view/ayah_note_dialog.dart';
import 'package:halaqa/generated/l10n.dart';
import 'package:halaqa/router/app_router.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:qcf_quran_plus/qcf_quran_plus.dart';

enum _BookmarksTab { bookmarks, errors }

/// Displays saved Quran bookmarks and saved Tasmee' errors from Hive with
/// options to open in Mushaf, edit, delete, or clear all.
class NotesView extends StatefulWidget {
  const NotesView({super.key});

  @override
  State<NotesView> createState() => _NotesViewState();
}

class _NotesViewState extends State<NotesView> {
  _BookmarksTab _selectedTab = _BookmarksTab.bookmarks;

  @override
  Widget build(BuildContext context) {
    final l10n = S.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';

    return ValueListenableBuilder<Box<NotesModel>>(
      valueListenable: HiveHelper.notesBox.listenable(),
      builder: (context, notesBox, _) {
        return ValueListenableBuilder<Box<TasmeeErrorModel>>(
          valueListenable: HiveHelper.errorsBox.listenable(),
          builder: (context, errorsBox, _) {
            final notes = notesBox.values.toList().reversed.toList();
            final errors = errorsBox.values.toList().reversed.toList();
            final hasItems = _selectedTab == _BookmarksTab.bookmarks
                ? notes.isNotEmpty
                : errors.isNotEmpty;

            return Scaffold(
              appBar: AppBar(
                title: Text(
                  _selectedTab == _BookmarksTab.bookmarks
                      ? l10n.notesTitle
                      : l10n.savedErrorsTab,
                ),
                centerTitle: true,
                actions: [
                  if (hasItems)
                    IconButton(
                      tooltip: l10n.deleteAllAction,
                      icon: Icon(
                        Icons.delete_sweep_rounded,
                        color: scheme.error,
                      ),
                      onPressed: () async {
                        final confirm = await showDialog<bool>(
                          context: context,
                          builder: (ctx) => AlertDialog(
                            title: Text(l10n.confirmDeleteTitle),
                            content: Text(
                              _selectedTab == _BookmarksTab.bookmarks
                                  ? l10n.confirmDeleteAllNotes
                                  : l10n.confirmDeleteAllErrors,
                            ),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(ctx, false),
                                child: Text(l10n.cancelAction),
                              ),
                              FilledButton(
                                onPressed: () => Navigator.pop(ctx, true),
                                child: Text(l10n.deleteAction),
                              ),
                            ],
                          ),
                        );
                        if (confirm == true) {
                          if (_selectedTab == _BookmarksTab.bookmarks) {
                            await HiveHelper.clearNotes();
                          } else {
                            await HiveHelper.clearErrors();
                          }
                        }
                      },
                    ),
                ],
              ),
              body: Align(
                alignment: Alignment.topCenter,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 820),
                  child: Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
                        child: CupertinoSlidingSegmentedControl<_BookmarksTab>(
                          groupValue: _selectedTab,
                          thumbColor: theme.cardColor,
                          children: {
                            _BookmarksTab.bookmarks: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 9,
                              ),
                              child: Text(
                                '${l10n.notesTitle} (${notes.length})',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            _BookmarksTab.errors: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 9,
                              ),
                              child: Text(
                                '${l10n.savedErrorsTab} (${errors.length})',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          },
                          onValueChanged: (tab) {
                            if (tab != null) {
                              setState(() => _selectedTab = tab);
                            }
                          },
                        ),
                      ),
                      Expanded(
                        child: _selectedTab == _BookmarksTab.bookmarks
                            ? _buildBookmarksList(
                                context,
                                notes,
                                l10n,
                                theme,
                                scheme,
                                isArabic,
                              )
                            : _buildErrorsList(
                                context,
                                errors,
                                l10n,
                                theme,
                                scheme,
                                isArabic,
                              ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildBookmarksList(
    BuildContext context,
    List<NotesModel> notes,
    S l10n,
    ThemeData theme,
    ColorScheme scheme,
    bool isArabic,
  ) {
    if (notes.isEmpty) {
      return _EmptyState(
        icon: Icons.bookmarks_outlined,
        title: l10n.noNotesYet,
        subtitle: l10n.noNotesSubtitle,
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      itemCount: notes.length,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final note = notes[index];
        final noteColor = Color(note.color);
        final surahName = isArabic
            ? getSurahNameArabic(note.surah)
            : getSurahName(note.surah);
        final page = getPageNumber(note.surah, note.verse);

        return Card(
          elevation: 0,
          color: scheme.surfaceContainerLow,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: BorderSide(
              color: noteColor.withValues(alpha: 0.45),
              width: 1.2,
            ),
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: () {
              context.push(
                AppRouter.kQuranPageRoute,
                extra: QuranPageRouteArgs(
                  initialPageIndex: page - 1,
                  highlightSurah: note.surah,
                  highlightAyah: note.verse,
                ),
              );
            },
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 10,
                        height: 10,
                        decoration: BoxDecoration(
                          color: noteColor,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          '${l10n.surahName(surahName)} • ${l10n.ayahNumber(note.verse)}',
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: noteColor,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: noteColor.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          l10n.quranPageLabel('$page'),
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                            color: noteColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: noteColor.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      getVerse(note.surah, note.verse),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      textDirection: TextDirection.rtl,
                      style: theme.textTheme.bodySmall?.copyWith(height: 1.6),
                    ),
                  ),
                  if (note.note.trim().isNotEmpty) ...[
                    const SizedBox(height: 10),
                    Text(
                      note.note,
                      style: theme.textTheme.bodyLarge?.copyWith(height: 1.6),
                    ),
                  ],
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      TextButton.icon(
                        onPressed: () {
                          context.push(
                            AppRouter.kQuranPageRoute,
                            extra: QuranPageRouteArgs(
                              initialPageIndex: page - 1,
                              highlightSurah: note.surah,
                              highlightAyah: note.verse,
                            ),
                          );
                        },
                        icon: const Icon(Icons.menu_book_rounded, size: 17),
                        label: Text(l10n.openInMushaf),
                      ),
                      IconButton(
                        tooltip: l10n.viewEditNoteAction,
                        icon: const Icon(Icons.edit_outlined, size: 20),
                        onPressed: () async {
                          final res = await AyahNoteDialog.show(
                            context,
                            surah: note.surah,
                            verse: note.verse,
                            existingNote: note,
                          );
                          if (res is AyahNoteSaved) {
                            await HiveHelper.updateNote(res.note);
                            ShowMessage.success(l10n.noteUpdatedMessage);
                          } else if (res is AyahNoteDeleted) {
                            await HiveHelper.deleteNote(res.id);
                            ShowMessage.success(l10n.noteDeletedMessage);
                          }
                        },
                      ),
                      IconButton(
                        tooltip: l10n.deleteAction,
                        icon: Icon(
                          Icons.delete_outline_rounded,
                          size: 20,
                          color: scheme.error,
                        ),
                        onPressed: () async {
                          await HiveHelper.deleteNote(note.id);
                          ShowMessage.success(l10n.noteDeletedMessage);
                        },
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
  }

  Widget _buildErrorsList(
    BuildContext context,
    List<TasmeeErrorModel> errors,
    S l10n,
    ThemeData theme,
    ColorScheme scheme,
    bool isArabic,
  ) {
    if (errors.isEmpty) {
      return _EmptyState(
        icon: Icons.warning_amber_rounded,
        title: l10n.noSavedErrorsYet,
        subtitle: l10n.noSavedErrorsSubtitle,
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      itemCount: errors.length,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final err = errors[index];
        final errColor = Color(err.color);
        final surahName = isArabic
            ? getSurahNameArabic(err.surah)
            : getSurahName(err.surah);
        final page = getPageNumber(err.surah, err.verse);

        return Card(
          elevation: 0,
          color: scheme.surfaceContainerLow,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: BorderSide(
              color: errColor.withValues(alpha: 0.45),
              width: 1.2,
            ),
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: () {
              context.push(
                AppRouter.kQuranPageRoute,
                extra: QuranPageRouteArgs(
                  initialPageIndex: page - 1,
                  highlightSurah: err.surah,
                  highlightAyah: err.verse,
                ),
              );
            },
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 10,
                        height: 10,
                        decoration: BoxDecoration(
                          color: errColor,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          '${l10n.surahName(surahName)} • ${l10n.ayahNumber(err.verse)}',
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: errColor,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: errColor.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          err.errorLabel,
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                            color: errColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: errColor.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            err.wordText.isNotEmpty
                                ? err.wordText
                                : '#${err.wordIndex + 1}',
                            textDirection: TextDirection.rtl,
                            style: theme.textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        Text(
                          l10n.quranPageLabel('$page'),
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      TextButton.icon(
                        onPressed: () {
                          context.push(
                            AppRouter.kQuranPageRoute,
                            extra: QuranPageRouteArgs(
                              initialPageIndex: page - 1,
                              highlightSurah: err.surah,
                              highlightAyah: err.verse,
                            ),
                          );
                        },
                        icon: const Icon(Icons.menu_book_rounded, size: 17),
                        label: Text(l10n.openInMushaf),
                      ),
                      IconButton(
                        tooltip: l10n.deleteAction,
                        icon: Icon(
                          Icons.delete_outline_rounded,
                          size: 20,
                          color: scheme.error,
                        ),
                        onPressed: () async {
                          await HiveHelper.deleteError(err.id);
                          ShowMessage.success(l10n.errorDeletedMessage);
                        },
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
  }
}

class _EmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;

  const _EmptyState({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: scheme.primary.withValues(alpha: 0.10),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 56, color: scheme.primary),
            ),
            const SizedBox(height: 16),
            Text(
              title,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
