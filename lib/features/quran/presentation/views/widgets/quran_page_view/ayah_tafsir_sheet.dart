import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:halaqa/core/helpers/show_message.dart';
import 'package:halaqa/core/theme/theme.dart';
import 'package:halaqa/features/quran/data/services/ayah_insights_service.dart';
import 'package:halaqa/features/quran/data/services/talqeen_audio_player.dart';
import 'package:halaqa/generated/l10n.dart';
import 'package:qcf_quran_plus/qcf_quran_plus.dart';

enum _TafsirTab { arabicTafsir, translation, englishTafsir }

/// Frosted-glass bottom sheet displaying Tafsir (Arabic & English) and
/// English Translation with quick Previous/Next Ayah navigation and audio play.
class AyahTafsirSheet extends StatefulWidget {
  final int surah;
  final int verse;

  const AyahTafsirSheet({
    super.key,
    required this.surah,
    required this.verse,
  });

  static Future<void> show(
    BuildContext context, {
    required int surah,
    required int verse,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: false,
      backgroundColor: Colors.transparent,
      builder: (_) => AyahTafsirSheet(surah: surah, verse: verse),
    );
  }

  @override
  State<AyahTafsirSheet> createState() => _AyahTafsirSheetState();
}

class _AyahTafsirSheetState extends State<AyahTafsirSheet> {
  late int _surah;
  late int _verse;
  _TafsirTab _selectedTab = _TafsirTab.arabicTafsir;

  @override
  void initState() {
    super.initState();
    _surah = widget.surah;
    _verse = widget.verse;
  }

  bool get _canGoPrev => _surah > 1 || _verse > 1;
  bool get _canGoNext =>
      _surah < totalSurahCount || _verse < getVerseCount(_surah);

  void _goPrevAyah() {
    if (!_canGoPrev) return;
    setState(() {
      if (_verse > 1) {
        _verse--;
      } else {
        _surah--;
        _verse = getVerseCount(_surah);
      }
    });
  }

  void _goNextAyah() {
    if (!_canGoNext) return;
    setState(() {
      final maxAyah = getVerseCount(_surah);
      if (_verse < maxAyah) {
        _verse++;
      } else {
        _surah++;
        _verse = 1;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    final insights = AyahInsightsService.instance;

    final String activeBody = switch (_selectedTab) {
      _TafsirTab.arabicTafsir => insights.getArabicTafsir(_surah, _verse),
      _TafsirTab.englishTafsir => insights.getEnglishTafsir(_surah, _verse),
      _TafsirTab.translation => insights.getEnglishTranslation(_surah, _verse),
    };

    final String sectionTitle = switch (_selectedTab) {
      _TafsirTab.arabicTafsir => s.arabicTafsir,
      _TafsirTab.translation => s.englishTranslation,
      _TafsirTab.englishTafsir => s.englishTafsir,
    };

    final bool isRtlBody = _selectedTab == _TafsirTab.arabicTafsir;
    final surahTitle = isArabic
        ? getSurahNameArabic(_surah)
        : getSurahName(_surah);

    return SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: 660,
            maxHeight: MediaQuery.sizeOf(context).height * 0.85,
          ),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: GlassSurface(
              radius: 30,
              blurSigma: 10,
              tintOpacity: 1.08,
              child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Gradient Header
                      Container(
                        padding: const EdgeInsets.fromLTRB(16, 12, 10, 12),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              scheme.primary.withValues(alpha: 0.15),
                              scheme.primary.withValues(alpha: 0.04),
                            ],
                          ),
                          border: Border(
                            bottom: BorderSide(
                              color: scheme.onSurface.withValues(alpha: 0.08),
                            ),
                          ),
                        ),
                        child: Row(
                              children: [
                                Container(
                                  width: 38,
                                  height: 38,
                                  decoration: BoxDecoration(
                                    color:
                                        scheme.primary.withValues(alpha: 0.14),
                                    borderRadius: BorderRadius.circular(12),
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
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        surahTitle,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: theme.textTheme.titleMedium
                                            ?.copyWith(
                                              fontWeight: FontWeight.w800,
                                            ),
                                      ),
                                      Text(
                                        '${s.ayahNumber(_verse)} / ${getVerseCount(_surah)}',
                                        style: theme.textTheme.bodySmall
                                            ?.copyWith(
                                              color: scheme.primary,
                                              fontWeight: FontWeight.w600,
                                            ),
                                      ),
                                    ],
                                  ),
                                ),
                                // Prev / Next Ayah
                                IconButton(
                                  tooltip: s.previousAyah,
                                  onPressed: _canGoPrev ? _goPrevAyah : null,
                                  icon: Icon(
                                    isArabic
                                        ? Icons.chevron_right_rounded
                                        : Icons.chevron_left_rounded,
                                  ),
                                ),
                                IconButton(
                                  tooltip: s.nextAyah,
                                  onPressed: _canGoNext ? _goNextAyah : null,
                                  icon: Icon(
                                    isArabic
                                        ? Icons.chevron_left_rounded
                                        : Icons.chevron_right_rounded,
                                  ),
                                ),
                                IconButton(
                                  tooltip: s.playAyah,
                                  icon: Icon(
                                    Icons.play_circle_outline_rounded,
                                    color: scheme.primary,
                                  ),
                                  onPressed: () {
                                    TalqeenAudioPlayer.instance.playRange(
                                      RecitationPlaybackConfig(
                                        startSurah: _surah,
                                        startAyah: _verse,
                                        endSurah: _surah,
                                        endAyah: _verse,
                                      ),
                                    );
                                  },
                                ),
                                IconButton(
                                  tooltip: s.copyAction,
                                  icon: const Icon(
                                    Icons.copy_rounded,
                                    size: 19,
                                  ),
                                  onPressed: () async {
                                    await Clipboard.setData(
                                      ClipboardData(text: activeBody),
                                    );
                                    ShowMessage.success(s.copiedMessage);
                                  },
                                ),
                                IconButton(
                                  icon: const Icon(Icons.close_rounded),
                                  onPressed: () => Navigator.pop(context),
                                ),
                              ],
                            ),
                      ),

                      const SizedBox(height: 12),

                      // Clean Pill Tab Bar
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: scheme.onSurface.withValues(alpha: 0.06),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Row(
                            children: [
                              _PillTabItem(
                                label: s.arabicTafsirTab,
                                isSelected:
                                    _selectedTab == _TafsirTab.arabicTafsir,
                                onTap: () => setState(
                                  () => _selectedTab = _TafsirTab.arabicTafsir,
                                ),
                              ),
                              _PillTabItem(
                                label: s.translationTab,
                                isSelected:
                                    _selectedTab == _TafsirTab.translation,
                                onTap: () => setState(
                                  () => _selectedTab = _TafsirTab.translation,
                                ),
                              ),
                              _PillTabItem(
                                label: s.englishTafsirTab,
                                isSelected:
                                    _selectedTab == _TafsirTab.englishTafsir,
                                onTap: () => setState(
                                  () =>
                                      _selectedTab = _TafsirTab.englishTafsir,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),

                      // Scrollable Content
                      Flexible(
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              // Ayah Card
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 14,
                                ),
                                decoration: BoxDecoration(
                                  color: scheme.primary.withValues(alpha: 0.08),
                                  borderRadius: BorderRadius.circular(18),
                                  border: Border.all(
                                    color:
                                        scheme.primary.withValues(alpha: 0.20),
                                  ),
                                ),
                                child: Text(
                                  getVerse(_surah, _verse),
                                  textDirection: TextDirection.rtl,
                                  textAlign: TextAlign.center,
                                  style: theme.textTheme.titleMedium?.copyWith(
                                    height: 1.9,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 12),

                              // Tafsir / Translation Reading Card
                              Container(
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  color: scheme.onSurface.withValues(alpha: 0.035),
                                  borderRadius: BorderRadius.circular(18),
                                  border: Border.all(
                                    color:
                                        scheme.onSurface.withValues(alpha: 0.08),
                                  ),
                                ),
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    Text(
                                      sectionTitle,
                                      style: theme.textTheme.labelMedium
                                          ?.copyWith(
                                            color: scheme.primary,
                                            fontWeight: FontWeight.w700,
                                          ),
                                    ),
                                    const SizedBox(height: 8),
                                    SelectableText(
                                      activeBody,
                                      textDirection: isRtlBody
                                          ? TextDirection.rtl
                                          : TextDirection.ltr,
                                      style: theme.textTheme.bodyLarge
                                          ?.copyWith(height: 1.85),
                                    ),
                                  ],
                                ),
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
  }
}

class _PillTabItem extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _PillTabItem({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 9),
          decoration: BoxDecoration(
            color: isSelected ? scheme.primary : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
            boxShadow: isSelected
                ? [
                    BoxShadow(
                      color: scheme.primary.withValues(alpha: 0.28),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ]
                : null,
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
              color: isSelected ? scheme.onPrimary : scheme.onSurfaceVariant,
            ),
          ),
        ),
      ),
    );
  }
}
