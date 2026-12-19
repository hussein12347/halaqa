import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:halaqa/core/helpers/local_storage_helper.dart';
import 'package:halaqa/features/quran/data/models/reciter_model.dart';
import 'package:halaqa/features/quran/data/services/talqeen_audio_download_service.dart';
import 'package:halaqa/features/quran/data/services/talqeen_audio_player.dart';
import 'package:halaqa/features/quran/data/services/talqeen_audio_utils.dart';
import 'package:halaqa/features/settings/presentation/widgets/labeled_control.dart';
import 'package:halaqa/router/app_router.dart';
import 'package:halaqa/features/settings/presentation/widgets/section_card.dart';
import 'package:halaqa/features/settings/presentation/widgets/settings_header.dart';

import '../../../../core/theme/widgets/font_selector.dart';
import '../../../../core/theme/widgets/language_selector.dart';
import '../../../../core/theme/widgets/palette_selector.dart';
import '../../../../core/theme/widgets/theme_extras.dart';
import '../../../../core/theme/widgets/theme_mode_selector.dart';
import '../../../../core/utils/assets.dart';
import '../../../../generated/l10n.dart';

class SettingsView extends StatelessWidget {
  const SettingsView({super.key});

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 920),
        child: ListView(
          padding: EdgeInsets.fromLTRB(
            14,
            12,
            14,
            MediaQuery.paddingOf(context).bottom > 0
                ? MediaQuery.paddingOf(context).bottom + 12
                : 16,
          ),
          children: [
            SettingsHeader(
              title: s.settingsTitle,
              subtitle: s.settingsSubtitle,
            ),
            const SizedBox(height: 12),

            // Mushaf, Reciter & Offline Audio Section (Quick Access)
            const _QuranAndAudioSectionCard(),
            const SizedBox(height: 12),

            // Appearance Section
            SectionCard(
              icon: Icons.palette_outlined,
              title: s.settingsAppearanceSection,
              children: [
                LabeledControl(
                  label: s.themeModeTitle,
                  child: const ThemeModeSelector(),
                ),
                const SizedBox(height: 14),
                LabeledControl(
                  label: s.themeColorTitle,
                  child: const PaletteSelector(),
                ),
                const SizedBox(height: 12),
                const AmoledSwitchTile(),
              ],
            ),
            const SizedBox(height: 12),

            // Typography & Language Section
            SectionCard(
              icon: Icons.translate_rounded,
              title: s.settingsTypographySection,
              children: [
                LabeledControl(
                  label: s.themeFontTitle,
                  child: const FontSelector(),
                ),
                const SizedBox(height: 14),
                LabeledControl(
                  label: s.themeLanguageTitle,
                  child: const LanguageSelector(),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // About & Reset Section
            SectionCard(
              icon: Icons.info_outline_rounded,
              title: s.settingsAboutSection,
              children: [
                Row(
                  children: [
                    SvgPicture.asset(
                      AppAssets.appIcon,
                      width: 40,
                      height: 40,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            s.appName,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 1),
                          Text(
                            s.appTagline,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: scheme.primaryContainer,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Text(
                        '${s.settingsVersionLabel} 1.0.0',
                        style: theme.textTheme.labelSmall?.copyWith(
                          fontSize: 10,
                          color: scheme.onPrimaryContainer,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Divider(
                  height: 1,
                  color: scheme.outlineVariant.withValues(alpha: 0.4),
                ),
                const SizedBox(height: 6),
                const Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: ResetThemeButton(),
                ),
              ],
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}

class _QuranAndAudioSectionCard extends StatefulWidget {
  const _QuranAndAudioSectionCard();

  @override
  State<_QuranAndAudioSectionCard> createState() =>
      _QuranAndAudioSectionCardState();
}

class _QuranAndAudioSectionCardState extends State<_QuranAndAudioSectionCard> {
  bool _isTajweed = false;

  @override
  void initState() {
    super.initState();
    _loadTajweed();
  }

  Future<void> _loadTajweed() async {
    final saved = await LocalStorageHelper.getIsTajweedMode();
    if (!mounted) return;
    setState(() => _isTajweed = saved ?? false);
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';

    return ListenableBuilder(
      listenable: Listenable.merge([
        TalqeenAudioPlayer.instance,
        TalqeenAudioDownloadService.instance,
      ]),
      builder: (context, _) {
        final audio = TalqeenAudioPlayer.instance;
        final downloadService = TalqeenAudioDownloadService.instance;
        final selectedReciter = audio.selectedReciter;
        final isDownloading = downloadService.isDownloading;
        final isPaused = downloadService.isPaused;
        final activeName = downloadService.activeReciter?.localizedName(
          isArabic,
        );

        String downloadSubtitle;
        if (isDownloading && activeName != null) {
          final pct = (downloadService.progress * 100).toStringAsFixed(0);
          downloadSubtitle = s.downloadingProgress(activeName, pct);
        } else if (isPaused && activeName != null) {
          downloadSubtitle = s.pausedReciter(activeName);
        } else {
          downloadSubtitle = s.audioDownloadsSubtitle;
        }

        return SectionCard(
          icon: Icons.auto_stories_outlined,
          title: s.mushafAndAudioSection,
          children: [
            // Tajweed toggle
            Container(
              decoration: BoxDecoration(
                color: scheme.surfaceContainerHighest.withValues(alpha: 0.35),
                borderRadius: BorderRadius.circular(14),
              ),
              child: SwitchListTile(
                dense: true,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 0,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                secondary: Container(
                  width: 36,
                  height: 36,
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: scheme.primary.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: SvgPicture.asset(
                    AppAssets.tajweedPaletteSvg,
                    colorFilter: ColorFilter.mode(
                      scheme.primary,
                      BlendMode.srcIn,
                    ),
                  ),
                ),
                title: Text(
                  s.tajweedColoringTitle,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                subtitle: Text(
                  s.tajweedColoringSubtitle,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                value: _isTajweed,
                onChanged: (value) async {
                  setState(() => _isTajweed = value);
                  await LocalStorageHelper.saveIsTajweedMode(value);
                },
              ),
            ),
            const SizedBox(height: 10),

            // Default Reciter selector
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: scheme.surfaceContainerHighest.withValues(alpha: 0.35),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 17,
                    backgroundImage: AssetImage(selectedReciter.imageAsset),
                    backgroundColor: scheme.primary.withValues(alpha: 0.14),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<ReciterModel>(
                        value: selectedReciter,
                        isExpanded: true,
                        borderRadius: BorderRadius.circular(18),
                        items: TalqeenAudioUtils.reciters.map((r) {
                          return DropdownMenuItem<ReciterModel>(
                            value: r,
                            child: Text(
                              '${r.localizedName(isArabic)} (${r.localizedMushafType(isArabic)})',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          );
                        }).toList(),
                        onChanged: (r) {
                          if (r != null) audio.setReciter(r);
                        },
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),

            // Offline Audio Downloads tile
            Container(
              decoration: BoxDecoration(
                color: scheme.surfaceContainerHighest.withValues(alpha: 0.35),
                borderRadius: BorderRadius.circular(14),
              ),
              child: ListTile(
                dense: true,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 2,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                leading: Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: scheme.primary.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    Icons.cloud_download_rounded,
                    size: 20,
                    color: scheme.primary,
                  ),
                ),
                title: Text(
                  s.manageAudioDownloadsTitle,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 1),
                    Text(
                      downloadSubtitle,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    if (isDownloading || isPaused) ...[
                      const SizedBox(height: 5),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                          value: downloadService.progress,
                          minHeight: 4,
                        ),
                      ),
                    ],
                  ],
                ),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (isDownloading)
                      IconButton(
                        visualDensity: VisualDensity.compact,
                        constraints: const BoxConstraints(
                          minWidth: 34,
                          minHeight: 34,
                        ),
                        padding: EdgeInsets.zero,
                        tooltip: s.pauseAction,
                        icon: const Icon(Icons.pause_circle_outline_rounded),
                        onPressed: downloadService.pauseDownload,
                      )
                    else if (isPaused)
                      IconButton(
                        visualDensity: VisualDensity.compact,
                        constraints: const BoxConstraints(
                          minWidth: 34,
                          minHeight: 34,
                        ),
                        padding: EdgeInsets.zero,
                        tooltip: s.resumeAction,
                        icon: Icon(
                          Icons.play_circle_outline_rounded,
                          color: scheme.primary,
                        ),
                        onPressed: downloadService.resumeDownload,
                      ),
                    Icon(
                      Icons.arrow_forward_ios_rounded,
                      size: 15,
                      color: scheme.primary,
                    ),
                  ],
                ),
                onTap: () {
                  context.push(AppRouter.kRecitersDownloadRoute);
                },
              ),
            ),
          ],
        );
      },
    );
  }
}
