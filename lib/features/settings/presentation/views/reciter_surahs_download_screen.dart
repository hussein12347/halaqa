import 'package:flutter/material.dart';
import 'package:halaqa/features/quran/data/models/reciter_model.dart';
import 'package:halaqa/features/quran/data/services/talqeen_audio_download_service.dart';
import 'package:halaqa/generated/l10n.dart';
import 'package:qcf_quran_plus/qcf_quran_plus.dart';

/// Screen for downloading, pausing, resuming, and deleting individual surahs
/// or the full Quran for a specific [ReciterModel].
class ReciterSurahsDownloadScreen extends StatefulWidget {
  final ReciterModel reciter;

  const ReciterSurahsDownloadScreen({
    super.key,
    required this.reciter,
  });

  @override
  State<ReciterSurahsDownloadScreen> createState() =>
      _ReciterSurahsDownloadScreenState();
}

class _ReciterSurahsDownloadScreenState
    extends State<ReciterSurahsDownloadScreen> {
  final TalqeenAudioDownloadService _service =
      TalqeenAudioDownloadService.instance;
  final TextEditingController _searchController = TextEditingController();

  Set<String> _downloadedCodes = {};
  String _query = '';
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _service.addListener(_onServiceChanged);
    _loadStats();
  }

  Future<void> _loadStats() async {
    final codes = await _service.getDownloadedCodes(
      widget.reciter.id,
      forceRefresh: true,
    );
    if (!mounted) return;
    setState(() {
      _downloadedCodes = Set<String>.from(codes);
      _loading = false;
    });
  }

  void _onServiceChanged() {
    if (!mounted) return;
    _service.getDownloadedCodes(widget.reciter.id).then((codes) {
      if (!mounted) return;
      setState(() {
        _downloadedCodes = Set<String>.from(codes);
      });
    });
  }

  @override
  void dispose() {
    _service.removeListener(_onServiceChanged);
    _searchController.dispose();
    super.dispose();
  }

  int _downloadedCountForSurah(int surah) {
    final prefix = surah.toString().padLeft(3, '0');
    int count = 0;
    for (final code in _downloadedCodes) {
      if (code.startsWith(prefix)) count++;
    }
    return count;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = S.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    final isActiveForThisReciter =
        _service.activeReciter?.id == widget.reciter.id &&
        (_service.isDownloading ||
            _service.isPaused ||
            _service.status == AudioDownloadStatus.error);

    final surahs = List.generate(totalSurahCount, (i) => i + 1).where((s) {
      if (_query.trim().isEmpty) return true;
      final q = _query.trim().toLowerCase();
      return getSurahNameArabic(s).contains(q) ||
          getSurahName(s).toLowerCase().contains(q) ||
          '$s'.contains(q);
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.reciter.localizedName(isArabic)),
        centerTitle: true,
      ),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 820),
          child: _loading
              ? const Center(child: CircularProgressIndicator())
              : Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                      child: _ReciterHeaderCard(
                        reciter: widget.reciter,
                        downloadedAyahs: _downloadedCodes.length,
                        isArabic: isArabic,
                        isDownloading: _service.isDownloading,
                        onDownloadAll: () => _service.downloadSurahRange(
                          widget.reciter,
                          1,
                          totalSurahCount,
                        ),
                        onDeleteAll: _downloadedCodes.isEmpty
                            ? null
                            : () async {
                                final confirm = await _confirmDelete(
                                  context,
                                  l10n.confirmDeleteAllReciter,
                                );
                                if (confirm) {
                                  await _service.deleteAllForReciter(
                                    widget.reciter.id,
                                  );
                                }
                              },
                      ),
                    ),
                    if (isActiveForThisReciter)
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 4,
                        ),
                        child: _ActiveProgressCard(
                          service: _service,
                          isArabic: isArabic,
                        ),
                      ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                      child: TextField(
                        controller: _searchController,
                        onChanged: (v) => setState(() => _query = v),
                        decoration: InputDecoration(
                          hintText: l10n.searchSurahHint,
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
                      child: ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                        itemCount: surahs.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 8),
                        itemBuilder: (context, index) {
                          final s = surahs[index];
                          final total = getVerseCount(s);
                          final downloaded = _downloadedCountForSurah(s);
                          final isComplete = downloaded >= total && total > 0;
                          final ratio = total > 0
                              ? (downloaded / total).clamp(0.0, 1.0)
                              : 0.0;

                          return Card(
                            elevation: 0,
                            color: scheme.surfaceContainerLow,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                              side: BorderSide(
                                color: scheme.outlineVariant.withValues(
                                  alpha: 0.4,
                                ),
                              ),
                            ),
                            child: ListTile(
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 6,
                              ),
                              leading: CircleAvatar(
                                backgroundColor: isComplete
                                    ? scheme.primary.withValues(alpha: 0.16)
                                    : scheme.surfaceContainerHighest,
                                child: Text(
                                  '$s',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w700,
                                    color: isComplete
                                        ? scheme.primary
                                        : scheme.onSurface,
                                  ),
                                ),
                              ),
                              title: Text(
                                isArabic
                                    ? getSurahNameArabic(s)
                                    : getSurahName(s),
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              subtitle: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const SizedBox(height: 4),
                                  Text(
                                    l10n.ayahProgressCount(downloaded, total),
                                    style: theme.textTheme.bodySmall,
                                  ),
                                  if (downloaded > 0) ...[
                                    const SizedBox(height: 5),
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(4),
                                      child: LinearProgressIndicator(
                                        value: ratio,
                                        minHeight: 4,
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  if (downloaded > 0)
                                    IconButton(
                                      tooltip: l10n.deleteAction,
                                      icon: Icon(
                                        Icons.delete_outline_rounded,
                                        color: scheme.error,
                                      ),
                                      onPressed: () => _service.deleteSurah(
                                        widget.reciter.id,
                                        s,
                                      ),
                                    ),
                                  if (!isComplete)
                                    IconButton(
                                      tooltip: l10n.downloadSurahAction,
                                      icon: Icon(
                                        Icons.download_rounded,
                                        color: scheme.primary,
                                      ),
                                      onPressed: () => _service
                                          .downloadSurahRange(
                                            widget.reciter,
                                            s,
                                            s,
                                          ),
                                    )
                                  else
                                    Icon(
                                      Icons.check_circle_rounded,
                                      color: scheme.primary,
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
    );
  }

  Future<bool> _confirmDelete(
    BuildContext context,
    String message,
  ) async {
    final s = S.of(context);
    final result = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(s.confirmDeleteTitle),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(s.cancelAction),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(s.deleteAction),
          ),
        ],
      ),
    );
    return result ?? false;
  }
}

class _ReciterHeaderCard extends StatelessWidget {
  final ReciterModel reciter;
  final int downloadedAyahs;
  final bool isArabic;
  final bool isDownloading;
  final VoidCallback onDownloadAll;
  final VoidCallback? onDeleteAll;

  const _ReciterHeaderCard({
    required this.reciter,
    required this.downloadedAyahs,
    required this.isArabic,
    required this.isDownloading,
    required this.onDownloadAll,
    required this.onDeleteAll,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final totalRatio = (downloadedAyahs / totalVerseCount).clamp(0.0, 1.0);

    return Card(
      elevation: 0,
      color: scheme.primaryContainer.withValues(alpha: 0.35),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: scheme.primary.withValues(alpha: 0.22)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 26,
                  backgroundImage: AssetImage(reciter.imageAsset),
                  backgroundColor: scheme.primary.withValues(alpha: 0.16),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        reciter.localizedName(isArabic),
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        '${reciter.localizedMushafType(isArabic)} • $downloadedAyahs / $totalVerseCount',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: LinearProgressIndicator(value: totalRatio, minHeight: 6),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: FilledButton.icon(
                    onPressed: isDownloading ? null : onDownloadAll,
                    icon: const Icon(Icons.cloud_download_rounded, size: 18),
                    label: Text(S.of(context).downloadFullQuran),
                  ),
                ),
                if (onDeleteAll != null) ...[
                  const SizedBox(width: 8),
                  OutlinedButton.icon(
                    onPressed: onDeleteAll,
                    icon: Icon(
                      Icons.delete_sweep_rounded,
                      size: 18,
                      color: scheme.error,
                    ),
                    label: Text(
                      S.of(context).deleteAllAction,
                      style: TextStyle(color: scheme.error),
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ActiveProgressCard extends StatelessWidget {
  final TalqeenAudioDownloadService service;
  final bool isArabic;

  const _ActiveProgressCard({
    required this.service,
    required this.isArabic,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final pct = (service.progress * 100).toStringAsFixed(0);
    final surahName = isArabic
        ? getSurahNameArabic(service.currentSurah)
        : getSurahName(service.currentSurah);

    return Card(
      elevation: 0,
      color: scheme.surfaceContainerHigh,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    service.status == AudioDownloadStatus.error
                        ? (service.errorMessage ?? 'Error')
                        : '$surahName (${service.currentAyah}) • ${service.completedCount}/${service.totalCount} ($pct%)',
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                    ),
                  ),
                ),
                if (service.isDownloading)
                  IconButton(
                    tooltip: S.of(context).pauseAction,
                    icon: const Icon(Icons.pause_circle_outline_rounded),
                    onPressed: service.pauseDownload,
                  )
                else if (service.isPaused)
                  IconButton(
                    tooltip: S.of(context).resumeAction,
                    icon: Icon(
                      Icons.play_circle_outline_rounded,
                      color: scheme.primary,
                    ),
                    onPressed: service.resumeDownload,
                  ),
                IconButton(
                  tooltip: S.of(context).cancelAction,
                  icon: Icon(Icons.cancel_outlined, color: scheme.error),
                  onPressed: service.cancelDownload,
                ),
              ],
            ),
            const SizedBox(height: 6),
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: LinearProgressIndicator(
                value: service.progress,
                minHeight: 6,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

