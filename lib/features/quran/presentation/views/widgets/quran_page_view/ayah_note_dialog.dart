import 'package:flutter/material.dart';
import 'package:halaqa/core/theme/theme.dart';
import 'package:halaqa/features/quran/data/models/notes_model.dart';
import 'package:halaqa/generated/l10n.dart';
import 'package:qcf_quran_plus/qcf_quran_plus.dart';

/// Result returned from [AyahNoteDialog] when saving, updating, or deleting a note.
sealed class AyahNoteDialogResult {
  const AyahNoteDialogResult();
}

class AyahNoteSaved extends AyahNoteDialogResult {
  final NotesModel note;
  const AyahNoteSaved(this.note);
}

class AyahNoteDeleted extends AyahNoteDialogResult {
  final String id;
  const AyahNoteDeleted(this.id);
}

/// Frosted-glass dialog to add, view, edit, or delete a note on a specific ayah.
class AyahNoteDialog extends StatefulWidget {
  final int surah;
  final int verse;
  final NotesModel? existingNote;

  const AyahNoteDialog({
    super.key,
    required this.surah,
    required this.verse,
    this.existingNote,
  });

  static Future<AyahNoteDialogResult?> show(
    BuildContext context, {
    required int surah,
    required int verse,
    NotesModel? existingNote,
  }) {
    return showDialog<AyahNoteDialogResult>(
      context: context,
      builder: (_) => AyahNoteDialog(
        surah: surah,
        verse: verse,
        existingNote: existingNote,
      ),
    );
  }

  @override
  State<AyahNoteDialog> createState() => _AyahNoteDialogState();
}

class _AyahNoteDialogState extends State<AyahNoteDialog> {
  static const List<int> _palette = [
    0xFFF59E0B, // Amber
    0xFF10B981, // Emerald
    0xFF3B82F6, // Blue
    0xFFEC4899, // Pink
    0xFF8B5CF6, // Violet
    0xFF14B8A6, // Teal
  ];

  late final TextEditingController _controller;
  late int _selectedColor;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.existingNote?.note ?? '');
    _selectedColor = widget.existingNote?.color ?? _palette.first;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = S.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    final isEditing = widget.existingNote != null;

    final surahName = isArabic
        ? getSurahNameArabic(widget.surah)
        : getSurahName(widget.surah);

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480),
        child: GlassSurface(
          radius: 28,
          blurSigma: 8,
          tintOpacity: 1.05,
          accentColor: Color(_selectedColor),
          child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: Color(_selectedColor).withValues(alpha: 0.16),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(
                            isEditing
                                ? Icons.bookmark_rounded
                                : Icons.bookmark_add_outlined,
                            color: Color(_selectedColor),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                isEditing
                                    ? l10n.viewEditNoteAction
                                    : l10n.addNoteAction,
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              Text(
                                '${l10n.surahName(surahName)} • ${l10n.ayahNumber(widget.verse)}',
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: scheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.close_rounded),
                          onPressed: () => Navigator.pop(context),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Color(_selectedColor).withValues(alpha: 0.10),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: Color(_selectedColor).withValues(alpha: 0.25),
                        ),
                      ),
                      child: Text(
                        getVerse(widget.surah, widget.verse),
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        textDirection: TextDirection.rtl,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          height: 1.7,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    TextField(
                      controller: _controller,
                      maxLines: 4,
                      minLines: 3,
                      autofocus: true,
                      decoration: InputDecoration(
                        hintText: l10n.noteContentHint,
                        filled: true,
                        fillColor: scheme.surfaceContainerHighest.withValues(
                          alpha: 0.35,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      l10n.noteHighlightColor,
                      style: theme.textTheme.labelLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: _palette.map((hex) {
                        final selected = hex == _selectedColor;
                        return GestureDetector(
                          onTap: () => setState(() => _selectedColor = hex),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 180),
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              color: Color(hex),
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: selected
                                    ? scheme.onSurface
                                    : Colors.transparent,
                                width: 2.5,
                              ),
                              boxShadow: selected
                                  ? [
                                      BoxShadow(
                                        color: Color(hex).withValues(alpha: 0.45),
                                        blurRadius: 10,
                                      ),
                                    ]
                                  : null,
                            ),
                            child: selected
                                ? const Icon(
                                    Icons.check_rounded,
                                    color: Colors.white,
                                    size: 18,
                                  )
                                : null,
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 18),
                    Row(
                      children: [
                        if (isEditing) ...[
                          OutlinedButton.icon(
                            onPressed: () {
                              Navigator.pop(
                                context,
                                AyahNoteDeleted(widget.existingNote!.id),
                              );
                            },
                            icon: Icon(
                              Icons.delete_outline_rounded,
                              color: scheme.error,
                              size: 18,
                            ),
                            label: Text(
                              l10n.deleteAction,
                              style: TextStyle(color: scheme.error),
                            ),
                          ),
                          const SizedBox(width: 10),
                        ],
                        Expanded(
                          child: FilledButton.icon(
                            onPressed: () {
                              final text = _controller.text.trim();
                              final note = NotesModel(
                                id:
                                    widget.existingNote?.id ??
                                    DateTime.now()
                                        .microsecondsSinceEpoch
                                        .toString(),
                                surah: widget.surah,
                                verse: widget.verse,
                                note: text,
                                color: _selectedColor,
                              );
                              Navigator.pop(context, AyahNoteSaved(note));
                            },
                            icon: const Icon(Icons.check_rounded),
                            label: Text(
                              isEditing
                                  ? l10n.updateNoteAction
                                  : l10n.saveNoteAction,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
  }
}

