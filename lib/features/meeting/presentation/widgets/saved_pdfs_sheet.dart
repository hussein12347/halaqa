import 'dart:io';

import 'package:flutter/material.dart';
import 'package:halaqa/core/helpers/hive_helper.dart';
import 'package:halaqa/core/theme/theme.dart';
import 'package:halaqa/features/meeting/data/models/saved_html_model.dart';
import 'package:halaqa/features/meeting/data/models/saved_pdf_model.dart';
import 'package:halaqa/features/meeting/presentation/widgets/interactive_html_board.dart';
import 'package:halaqa/features/meeting/presentation/widgets/interactive_pdf_board.dart';
import 'package:halaqa/generated/l10n.dart';

/// Frosted-glass bottom sheet listing all locally saved PDFs and HTML pages so
/// students and teachers can open or delete them offline anytime from the app.
Future<void> showSavedPdfsSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) => const _SavedLibrarySheet(),
  );
}

class _SavedLibrarySheet extends StatefulWidget {
  const _SavedLibrarySheet();

  @override
  State<_SavedLibrarySheet> createState() => _SavedLibrarySheetState();
}

class _SavedLibrarySheetState extends State<_SavedLibrarySheet> {
  late List<SavedPdfModel> _pdfs;
  late List<SavedHtmlModel> _htmls;
  int _tab = 0; // 0 = PDFs, 1 = HTML Pages

  @override
  void initState() {
    super.initState();
    _pdfs = HiveHelper.getAllSavedPdfs();
    _htmls = HiveHelper.getAllSavedHtmls();
  }

  void _refresh() {
    setState(() {
      _pdfs = HiveHelper.getAllSavedPdfs();
      _htmls = HiveHelper.getAllSavedHtmls();
    });
  }

  String _formatBytes(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }

  Future<void> _deletePdf(SavedPdfModel pdf) async {
    await HiveHelper.deleteSavedPdf(pdf.id);
    try {
      final f = File(pdf.filePath);
      if (await f.exists()) await f.delete();
    } catch (_) {}
    _refresh();
  }

  Future<void> _deleteHtml(SavedHtmlModel html) async {
    await HiveHelper.deleteSavedHtml(html.id);
    try {
      final f = File(html.filePath);
      if (await f.exists()) await f.delete();
    } catch (_) {}
    _refresh();
  }

  void _openPdf(SavedPdfModel pdf) {
    Navigator.of(context).pop();
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => InteractivePdfBoard(savedPdf: pdf),
      ),
    );
  }

  void _openHtml(SavedHtmlModel html) {
    Navigator.of(context).pop();
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => InteractiveHtmlBoard(savedHtml: html),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final primary = Theme.of(context).colorScheme.primary;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
        child: GlassSurface(
          radius: 26,
          blurSigma: 14,
          tintOpacity: isDark ? 0.78 : 0.82,
          useGradient: false,
          padding: const EdgeInsets.fromLTRB(18, 16, 18, 18),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.sizeOf(context).height * 0.75,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(9),
                      decoration: BoxDecoration(
                        color: primary.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        Icons.folder_copy_rounded,
                        color: primary,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            s.savedLibraryTitle,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          Text(
                            s.savedLibrarySubtitle,
                            style: TextStyle(
                              fontSize: 12,
                              color: Theme.of(context)
                                  .colorScheme
                                  .onSurface
                                  .withValues(alpha: 0.68),
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.close_rounded),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _TabPill(
                        label: '${s.savedPdfsTab} (${_pdfs.length})',
                        icon: Icons.picture_as_pdf_rounded,
                        selected: _tab == 0,
                        onTap: () => setState(() => _tab = 0),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _TabPill(
                        label: '${s.savedHtmlsTab} (${_htmls.length})',
                        icon: Icons.language_rounded,
                        selected: _tab == 1,
                        onTap: () => setState(() => _tab = 1),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                if (_tab == 0) ...[
                  if (_pdfs.isEmpty)
                    _EmptyState(
                      icon: Icons.folder_open_rounded,
                      title: s.noSavedPdfsYet,
                      subtitle: s.noSavedPdfsSubtitle,
                    )
                  else
                    Flexible(
                      child: ListView.separated(
                        shrinkWrap: true,
                        itemCount: _pdfs.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 8),
                        itemBuilder: (context, index) {
                          final item = _pdfs[index];
                          return _FileCard(
                            icon: Icons.picture_as_pdf_rounded,
                            title: item.fileName,
                            sizeLabel: _formatBytes(item.fileSize),
                            badge: item.saveAnnotations
                                ? s.annotationsSavedBadge
                                : null,
                            openLabel: s.openPdfAction,
                            onOpen: () => _openPdf(item),
                            onDelete: () => _deletePdf(item),
                          );
                        },
                      ),
                    ),
                ] else ...[
                  if (_htmls.isEmpty)
                    _EmptyState(
                      icon: Icons.language_rounded,
                      title: s.noSavedHtmlsYet,
                      subtitle: s.noSavedHtmlsSubtitle,
                    )
                  else
                    Flexible(
                      child: ListView.separated(
                        shrinkWrap: true,
                        itemCount: _htmls.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 8),
                        itemBuilder: (context, index) {
                          final item = _htmls[index];
                          return _FileCard(
                            icon: Icons.language_rounded,
                            title: item.fileName,
                            sizeLabel: _formatBytes(item.fileSize),
                            badge: null,
                            openLabel: s.openPdfAction,
                            onOpen: () => _openHtml(item),
                            onDelete: () => _deleteHtml(item),
                          );
                        },
                      ),
                    ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _TabPill extends StatelessWidget {
  const _TabPill({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
        decoration: BoxDecoration(
          color: selected
              ? primary.withValues(alpha: 0.16)
              : Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.05),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected
                ? primary.withValues(alpha: 0.5)
                : Colors.transparent,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 16,
              color: selected
                  ? primary
                  : Theme.of(context).colorScheme.onSurfaceVariant,
            ),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                label,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: selected
                      ? primary
                      : Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 32),
      child: Column(
        children: [
          Icon(icon, size: 42, color: primary.withValues(alpha: 0.55)),
          const SizedBox(height: 10),
          Text(
            title,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12,
              color: Theme.of(context)
                  .colorScheme
                  .onSurface
                  .withValues(alpha: 0.65),
            ),
          ),
        ],
      ),
    );
  }
}

class _FileCard extends StatelessWidget {
  const _FileCard({
    required this.icon,
    required this.title,
    required this.sizeLabel,
    required this.badge,
    required this.openLabel,
    required this.onOpen,
    required this.onDelete,
  });

  final IconData icon;
  final String title;
  final String sizeLabel;
  final String? badge;
  final String openLabel;
  final VoidCallback onOpen;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return GlassSurface(
      radius: 16,
      blurSigma: 8,
      tintOpacity: isDark ? 0.45 : 0.55,
      useGradient: false,
      withShadow: false,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      child: Row(
        children: [
          Icon(icon, color: primary, size: 26),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 13.5,
                  ),
                ),
                const SizedBox(height: 3),
                Row(
                  children: [
                    Text(
                      sizeLabel,
                      style: TextStyle(
                        fontSize: 11,
                        color: Theme.of(context)
                            .colorScheme
                            .onSurface
                            .withValues(alpha: 0.6),
                      ),
                    ),
                    if (badge != null) ...[
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: primary.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          badge!,
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: primary,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
          TextButton(onPressed: onOpen, child: Text(openLabel)),
          IconButton(
            onPressed: onDelete,
            icon: const Icon(
              Icons.delete_outline_rounded,
              size: 20,
              color: Color(0xFFDC2626),
            ),
          ),
        ],
      ),
    );
  }
}
