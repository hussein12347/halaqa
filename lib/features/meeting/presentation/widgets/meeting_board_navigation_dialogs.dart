import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:halaqa/core/theme/theme.dart';
import 'package:halaqa/generated/l10n.dart';
import 'package:qcf_quran_plus/qcf_quran_plus.dart';

/// Frosted-glass dialog to jump directly to a specific page (`1..maxPage`).
Future<int?> showGoToPageDialog(
  BuildContext context, {
  required int currentPage,
  required int maxPage,
}) {
  final controller = TextEditingController(text: '$currentPage');
  return showDialog<int>(
    context: context,
    builder: (ctx) {
      final l10n = S.of(ctx);
      final isDark = Theme.of(ctx).brightness == Brightness.dark;
      void submit() {
        final parsed = int.tryParse(controller.text.trim());
        if (parsed != null && parsed >= 1 && parsed <= maxPage) {
          Navigator.of(ctx).pop(parsed);
        }
      }

      return Dialog(
        backgroundColor: Colors.transparent,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 320),
          child: GlassSurface(
            radius: 24,
            blurSigma: 14,
            tintOpacity: isDark ? 0.78 : 0.85,
            useGradient: false,
            padding: const EdgeInsets.all(18),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.pin_outlined,
                      color: Theme.of(ctx).colorScheme.primary,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        '${l10n.openPdfAction} (1 - $maxPage)',
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 15,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.of(ctx).pop(),
                      icon: const Icon(Icons.close_rounded, size: 18),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: controller,
                  autofocus: true,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  onSubmitted: (_) => submit(),
                  decoration: InputDecoration(
                    hintText: '1 - $maxPage',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                FilledButton(
                  onPressed: submit,
                  child: Text(l10n.openPdfAction),
                ),
              ],
            ),
          ),
        ),
      );
    },
  );
}

/// Frosted-glass Quran Surah Index (الفهرس) sheet returning the chosen Surah's
/// starting Mushaf page (`1..604`).
Future<int?> showMeetingSurahIndexSheet(BuildContext context) {
  return showModalBottomSheet<int>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) => const _MeetingSurahIndexSheet(),
  );
}

class _MeetingSurahIndexSheet extends StatefulWidget {
  const _MeetingSurahIndexSheet();

  @override
  State<_MeetingSurahIndexSheet> createState() =>
      _MeetingSurahIndexSheetState();
}

class _MeetingSurahIndexSheetState extends State<_MeetingSurahIndexSheet> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final l10n = S.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primary = Theme.of(context).colorScheme.primary;
    final q = _query.trim().toLowerCase();

    final surahs = <int>[
      for (int s = 1; s <= 114; s++)
        if (q.isEmpty ||
            getSurahNameArabic(s).contains(q) ||
            getSurahNameEnglish(s).toLowerCase().contains(q) ||
            '$s' == q)
          s,
    ];

    return SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: 520,
            maxHeight: MediaQuery.sizeOf(context).height * 0.78,
          ),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: GlassSurface(
              radius: 26,
              blurSigma: 14,
              tintOpacity: isDark ? 0.78 : 0.85,
              useGradient: false,
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      Icon(Icons.menu_book_rounded, color: primary),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          l10n.quranKareemTitle,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.of(context).pop(),
                        icon: const Icon(Icons.close_rounded),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    onChanged: (v) => setState(() => _query = v),
                    decoration: InputDecoration(
                      prefixIcon: const Icon(Icons.search_rounded, size: 20),
                      hintText: l10n.searchAyahHint,
                      isDense: true,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Flexible(
                    child: ListView.separated(
                      shrinkWrap: true,
                      itemCount: surahs.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 6),
                      itemBuilder: (context, idx) {
                        final surah = surahs[idx];
                        final page = getPageNumber(surah, 1);
                        return InkWell(
                          borderRadius: BorderRadius.circular(14),
                          onTap: () => Navigator.of(context).pop(page),
                          child: GlassSurface(
                            radius: 14,
                            blurSigma: 6,
                            tintOpacity: isDark ? 0.45 : 0.55,
                            useGradient: false,
                            withShadow: false,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 10,
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 30,
                                  height: 30,
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    color: primary.withValues(alpha: 0.14),
                                    borderRadius: BorderRadius.circular(9),
                                  ),
                                  child: Text(
                                    '$surah',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w800,
                                      color: primary,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    getSurahNameArabic(surah),
                                    style: const TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                                Text(
                                  l10n.quranPageLabel(page),
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: primary,
                                  ),
                                ),
                              ],
                            ),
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
  }
}

