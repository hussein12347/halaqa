import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:halaqa/features/quran/data/models/reciter_model.dart';
import 'package:halaqa/features/quran/data/services/talqeen_audio_download_service.dart';
import 'package:halaqa/features/quran/data/services/talqeen_audio_utils.dart';
import 'package:halaqa/generated/l10n.dart';
import 'package:halaqa/router/app_router.dart';
import 'package:qcf_quran_plus/qcf_quran_plus.dart';

/// Searchable list of all 45 Talqeen reciters with offline download progress.
class RecitersDownloadScreen extends StatefulWidget {
  const RecitersDownloadScreen({super.key});

  @override
  State<RecitersDownloadScreen> createState() => _RecitersDownloadScreenState();
}

class _RecitersDownloadScreenState extends State<RecitersDownloadScreen> {
  final TalqeenAudioDownloadService _service =
      TalqeenAudioDownloadService.instance;
  final TextEditingController _searchController = TextEditingController();

  Map<String, int> _counts = {};
  String _query = '';
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _service.addListener(_refreshCounts);
    _refreshCounts();
  }

  Future<void> _refreshCounts() async {
    final counts = await _service.getAllRecitersDownloadedCounts();
    if (!mounted) return;
    setState(() {
      _counts = counts;
      _loading = false;
    });
  }

  @override
  void dispose() {
    _service.removeListener(_refreshCounts);
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';

    final filtered = TalqeenAudioUtils.reciters.where((r) {
      if (_query.trim().isEmpty) return true;
      final q = _query.trim().toLowerCase();
      return r.nameAr.toLowerCase().contains(q) ||
          r.nameEn.toLowerCase().contains(q) ||
          r.musshafTypeAr.toLowerCase().contains(q);
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(s.recitationAudioDownloadsTitle),
        centerTitle: true,
      ),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 820),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                child: TextField(
                  controller: _searchController,
                  onChanged: (v) => setState(() => _query = v),
                  decoration: InputDecoration(
                    hintText: s.searchReciterHint,
                    prefixIcon: const Icon(Icons.search_rounded),
                    suffixIcon: _query.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.close_rounded),
                            onPressed: () {
                              _searchController.clear();
                              setState(() => _query = '');
                            },
                          )
                        : null,
                    filled: true,
                    fillColor: scheme.surfaceContainerHighest.withValues(
                      alpha: 0.45,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ),
              Expanded(
                child: _loading
                    ? const Center(child: CircularProgressIndicator())
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 6, 16, 24),
                        itemCount: filtered.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 8),
                        itemBuilder: (context, index) {
                          final reciter = filtered[index];
                          final count = _counts[reciter.id] ?? 0;
                          final ratio = (count / totalVerseCount).clamp(
                            0.0,
                            1.0,
                          );
                          final isDownloadingThis =
                              _service.isDownloading &&
                              _service.activeReciter?.id == reciter.id;

                          return _ReciterDownloadTile(
                            reciter: reciter,
                            downloadedCount: count,
                            ratio: ratio,
                            isDownloading: isDownloadingThis,
                            isArabic: isArabic,
                            onTap: () async {
                              await context.push<void>(
                                AppRouter.kReciterSurahsDownloadRoute,
                                extra: reciter,
                              );
                              _refreshCounts();
                            },
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ReciterDownloadTile extends StatelessWidget {
  final ReciterModel reciter;
  final int downloadedCount;
  final double ratio;
  final bool isDownloading;
  final bool isArabic;
  final VoidCallback onTap;

  const _ReciterDownloadTile({
    required this.reciter,
    required this.downloadedCount,
    required this.ratio,
    required this.isDownloading,
    required this.isArabic,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Card(
      elevation: 0,
      color: scheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(
          color: isDownloading
              ? scheme.primary.withValues(alpha: 0.45)
              : scheme.outlineVariant.withValues(alpha: 0.4),
        ),
      ),
      child: ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        leading: CircleAvatar(
          radius: 24,
          backgroundImage: AssetImage(reciter.imageAsset),
          backgroundColor: scheme.primary.withValues(alpha: 0.14),
        ),
        title: Text(
          reciter.localizedName(isArabic),
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 2),
            Text(
              S.of(context).reciterAyahsProgress(
                reciter.localizedMushafType(isArabic),
                downloadedCount,
                totalVerseCount,
              ),
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            if (downloadedCount > 0 || isDownloading) ...[
              const SizedBox(height: 6),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: isDownloading ? null : ratio,
                  minHeight: 4,
                ),
              ),
            ],
          ],
        ),
        trailing: Icon(
          Icons.arrow_forward_ios_rounded,
          size: 16,
          color: scheme.primary,
        ),
      ),
    );
  }
}

