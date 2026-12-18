import 'package:flutter/material.dart';
import 'package:qcf_quran_plus/qcf_quran_plus.dart';

class SurahDownloadTile extends StatelessWidget {
  const SurahDownloadTile({
    super.key,
    required this.surahNumber,
    required this.downloadedBytes,
    required this.isArabicUi,
    required this.isSelected,
    required this.isActiveDownloading,
    required this.isActivePaused,
    required this.onToggleSelect,
    required this.onDownload,
    required this.onPause,
    required this.onResume,
    required this.onDelete,
  });

  final int surahNumber;
  final int downloadedBytes;
  final bool isArabicUi;
  final bool isSelected;
  final bool isActiveDownloading;
  final bool isActivePaused;
  final VoidCallback onToggleSelect;
  final VoidCallback onDownload;
  final VoidCallback onPause;
  final VoidCallback onResume;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final totalAyahs = getVerseCount(surahNumber);
    final isComplete = downloadedBytes > 0;
    final sizeMb = (downloadedBytes / (1024 * 1024)).toStringAsFixed(1);

    final name = isArabicUi
        ? getSurahNameArabic(surahNumber)
        : getSurahName(surahNumber);

    return Container(
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isSelected
              ? scheme.primary
              : scheme.outlineVariant.withValues(alpha: 0.4),
        ),
      ),
      child: ListTile(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        leading: Checkbox(
          value: isSelected,
          onChanged: (_) => onToggleSelect(),
        ),
        title: Text(
          '$surahNumber. $name',
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        subtitle: Text(
          isComplete
              ? (isArabicUi
                  ? 'محملة ($sizeMb ميجابايت)'
                  : 'Downloaded ($sizeMb MB)')
              : (isArabicUi ? '$totalAyahs آية' : '$totalAyahs ayahs'),
          style: theme.textTheme.bodySmall?.copyWith(
            color: isComplete ? Colors.green : scheme.onSurfaceVariant,
          ),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (isActiveDownloading)
              IconButton(
                tooltip: isArabicUi ? 'إيقاف مؤقت' : 'Pause',
                icon: Icon(Icons.pause_circle_outline_rounded,
                    color: scheme.primary),
                onPressed: onPause,
              )
            else if (isActivePaused)
              IconButton(
                tooltip: isArabicUi ? 'استئناف' : 'Resume',
                icon: Icon(Icons.play_circle_outline_rounded,
                    color: scheme.primary),
                onPressed: onResume,
              )
            else if (!isComplete)
              IconButton(
                tooltip: isArabicUi ? 'تنزيل' : 'Download',
                icon: Icon(Icons.download_rounded, color: scheme.primary),
                onPressed: onDownload,
              )
            else
              const Icon(Icons.check_circle_rounded, color: Colors.green),
            if (isComplete)
              IconButton(
                tooltip: isArabicUi ? 'حذف' : 'Delete',
                icon: const Icon(
                  Icons.delete_outline_rounded,
                  color: Colors.redAccent,
                ),
                onPressed: onDelete,
              ),
          ],
        ),
      ),
    );
  }
}

