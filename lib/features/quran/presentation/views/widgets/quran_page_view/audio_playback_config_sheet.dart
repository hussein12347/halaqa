import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:halaqa/core/theme/theme.dart';
import 'package:halaqa/features/quran/data/models/reciter_model.dart';
import 'package:halaqa/features/quran/data/services/talqeen_audio_player.dart';
import 'package:halaqa/features/quran/data/services/talqeen_audio_utils.dart';
import 'package:halaqa/generated/l10n.dart';
import 'package:qcf_quran_plus/qcf_quran_plus.dart';

enum _RangePreset { ayah, page, surah, custom }

/// Professional frosted-glass sheet to configure recitation range, repeat
/// counts, verse gap, sleep timer, and reciter with preset & custom inputs.
class AudioPlaybackConfigSheet extends StatefulWidget {
  final int initialPageNumber;
  final int? initialStartSurah;
  final int? initialStartAyah;

  const AudioPlaybackConfigSheet({
    super.key,
    required this.initialPageNumber,
    this.initialStartSurah,
    this.initialStartAyah,
  });

  static Future<void> show(
    BuildContext context, {
    required int currentPageNumber,
    int? initialStartSurah,
    int? initialStartAyah,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: false,
      backgroundColor: Colors.transparent,
      builder: (_) => AudioPlaybackConfigSheet(
        initialPageNumber: currentPageNumber,
        initialStartSurah: initialStartSurah,
        initialStartAyah: initialStartAyah,
      ),
    );
  }

  @override
  State<AudioPlaybackConfigSheet> createState() =>
      _AudioPlaybackConfigSheetState();
}

class _AudioPlaybackConfigSheetState extends State<AudioPlaybackConfigSheet> {
  final TalqeenAudioPlayer _audio = TalqeenAudioPlayer.instance;

  late int _startSurah;
  late int _startAyah;
  late int _endSurah;
  late int _endAyah;
  int _verseRepeat = 1;
  int _rangeRepeat = 1;
  int _verseGapSeconds = 0;
  int _sleepTimerMinutes = 0;
  _RangePreset _activePreset = _RangePreset.page;

  @override
  void initState() {
    super.initState();
    final existing = _audio.config;
    if (widget.initialStartSurah != null && widget.initialStartAyah != null) {
      _startSurah = widget.initialStartSurah!;
      _startAyah = widget.initialStartAyah!;
      _endSurah = _startSurah;
      _endAyah = getVerseCount(_endSurah);
      _activePreset = _RangePreset.custom;
      if (existing != null) {
        _verseRepeat = existing.verseRepeat;
        _rangeRepeat = existing.rangeRepeat;
        _verseGapSeconds = existing.verseGapSeconds;
        _sleepTimerMinutes = existing.sleepTimerMinutes;
      }
    } else if (existing != null && _audio.hasActiveSession) {
      _startSurah = existing.startSurah;
      _startAyah = existing.startAyah;
      _endSurah = existing.endSurah;
      _endAyah = existing.endAyah;
      _verseRepeat = existing.verseRepeat;
      _rangeRepeat = existing.rangeRepeat;
      _verseGapSeconds = existing.verseGapSeconds;
      _sleepTimerMinutes = existing.sleepTimerMinutes;
      _activePreset = _RangePreset.custom;
    } else {
      _applyPagePreset();
    }
  }

  void _applyPagePreset() {
    final pageData = getPageData(widget.initialPageNumber.clamp(1, 604));
    if (pageData.isNotEmpty) {
      final first = pageData.first;
      final last = pageData.last;
      _startSurah = (first['surah'] as int?) ?? 1;
      _startAyah = (first['start'] as int?) ?? 1;
      _endSurah = (last['surah'] as int?) ?? _startSurah;
      _endAyah = (last['end'] as int?) ?? getVerseCount(_endSurah);
    } else {
      _startSurah = 1;
      _startAyah = 1;
      _endSurah = 1;
      _endAyah = getVerseCount(1);
    }
    _activePreset = _RangePreset.page;
  }

  void _applySurahPreset() {
    _startAyah = 1;
    _endSurah = _startSurah;
    _endAyah = getVerseCount(_startSurah);
    _activePreset = _RangePreset.surah;
  }

  void _applySingleAyahPreset() {
    final baseSurah = widget.initialStartSurah ?? _startSurah;
    final baseAyah = widget.initialStartAyah ?? _startAyah;
    _startSurah = baseSurah;
    _startAyah = baseAyah;
    _endSurah = baseSurah;
    _endAyah = baseAyah;
    _activePreset = _RangePreset.ayah;
  }

  void _normalizeRange({required bool changedStart}) {
    _startSurah = _startSurah.clamp(1, totalSurahCount);
    _endSurah = _endSurah.clamp(1, totalSurahCount);
    _startAyah = _startAyah.clamp(1, getVerseCount(_startSurah));
    _endAyah = _endAyah.clamp(1, getVerseCount(_endSurah));

    if (_startSurah > _endSurah ||
        (_startSurah == _endSurah && _startAyah > _endAyah)) {
      if (changedStart) {
        if (_startSurah > _endSurah) {
          _endSurah = _startSurah;
          _endAyah = getVerseCount(_endSurah);
        } else {
          _endAyah = _startAyah;
        }
      } else {
        if (_endSurah < _startSurah) {
          _startSurah = _endSurah;
          _startAyah = 1;
        } else {
          _startAyah = _endAyah;
        }
      }
    }
  }

  int _calculateTotalAyahs() {
    int fromS = _startSurah;
    int fromA = _startAyah;
    int toS = _endSurah;
    int toA = _endAyah;
    if (fromS > toS || (fromS == toS && fromA > toA)) {
      fromS = _endSurah;
      fromA = _endAyah;
      toS = _startSurah;
      toA = _startAyah;
    }
    if (fromS == toS) return (toA - fromA + 1).clamp(1, 300);
    int total = getVerseCount(fromS) - fromA + 1;
    for (int s = fromS + 1; s < toS; s++) {
      total += getVerseCount(s);
    }
    total += toA;
    return total;
  }

  Future<void> _promptCustomNumber({
    required String title,
    required String hint,
    required int currentValue,
    required int minValue,
    required int maxValue,
    required List<int> presets,
    required String Function(int) presetLabel,
    required ValueChanged<int> onSaved,
  }) async {
    final picked = await showDialog<int>(
      context: context,
      builder: (_) => _CustomNumberDialog(
        title: title,
        hint: hint,
        initialText: currentValue >= minValue ? '$currentValue' : '',
        currentValue: currentValue,
        minValue: minValue,
        maxValue: maxValue,
        presets: presets,
        presetLabel: presetLabel,
      ),
    );
    if (picked != null && mounted) {
      onSaved(picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = S.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    final reciter = _audio.selectedReciter;
    final totalSelectedAyahs = _calculateTotalAyahs();

    final size = MediaQuery.sizeOf(context);
    final isCompact = size.width < 480 || size.height < 760;

    return SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: 560,
            maxHeight: size.height * (isCompact ? 0.78 : 0.86),
          ),
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              12,
              8,
              12,
              8 + MediaQuery.viewInsetsOf(context).bottom,
            ),
            child: GlassSurface(
              radius: 26,
              blurSigma: 10,
              tintOpacity: 1.08,
              child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Header
                      Container(
                        padding: EdgeInsets.fromLTRB(
                          14,
                          isCompact ? 10 : 12,
                          10,
                          isCompact ? 10 : 12,
                        ),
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
                                  width: 42,
                                  height: 42,
                                  decoration: BoxDecoration(
                                    color:
                                        scheme.primary.withValues(alpha: 0.14),
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                  child: Icon(
                                    Icons.graphic_eq_rounded,
                                    color: scheme.primary,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        l10n.playbackSettingsTitle,
                                        style: theme.textTheme.titleMedium
                                            ?.copyWith(
                                              fontWeight: FontWeight.w800,
                                            ),
                                      ),
                                      Text(
                                        l10n.playbackSettingsSubtitle,
                                        style: theme.textTheme.bodySmall
                                            ?.copyWith(
                                              color: scheme.onSurfaceVariant,
                                            ),
                                      ),
                                    ],
                                  ),
                                ),
                                if (_audio.hasActiveSession)
                                  TextButton.icon(
                                    onPressed: () async {
                                      await _audio.stop();
                                      if (context.mounted) {
                                        Navigator.pop(context);
                                      }
                                    },
                                    icon: Icon(
                                      Icons.stop_circle_outlined,
                                      color: scheme.error,
                                      size: 18,
                                    ),
                                    label: Text(
                                      l10n.stopAction,
                                      style: TextStyle(color: scheme.error),
                                    ),
                                  )
                                else
                                  IconButton(
                                    icon: const Icon(Icons.close_rounded),
                                    onPressed: () => Navigator.pop(context),
                                  ),
                              ],
                            ),
                      ),

                      // Body
                      Flexible(
                        child: SingleChildScrollView(
                          padding: EdgeInsets.fromLTRB(
                            14,
                            isCompact ? 12 : 16,
                            14,
                            12,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              _ReciterDropdownField(
                                selected: reciter,
                                isArabic: isArabic,
                                onChanged: (value) async {
                                  if (value == null) return;
                                  await _audio.setReciter(value);
                                  if (mounted) setState(() {});
                                },
                              ),
                              const SizedBox(height: 16),

                              // Range header + presets + count
                              Row(
                                children: [
                                  Icon(
                                    Icons.tune_rounded,
                                    size: 16,
                                    color: scheme.primary,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    l10n.recitationRange,
                                    style: theme.textTheme.labelLarge?.copyWith(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color: scheme.primary.withValues(
                                        alpha: 0.12,
                                      ),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Text(
                                      l10n.quranAyahsCount(totalSelectedAyahs),
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w700,
                                        color: scheme.primary,
                                      ),
                                    ),
                                  ),
                                  const Spacer(),
                                  _PresetChip(
                                    label: l10n.presetAyah,
                                    isSelected:
                                        _activePreset == _RangePreset.ayah,
                                    onTap: () =>
                                        setState(_applySingleAyahPreset),
                                  ),
                                  const SizedBox(width: 6),
                                  _PresetChip(
                                    label: l10n.presetPage,
                                    isSelected:
                                        _activePreset == _RangePreset.page,
                                    onTap: () => setState(_applyPagePreset),
                                  ),
                                  const SizedBox(width: 6),
                                  _PresetChip(
                                    label: l10n.presetSurah,
                                    isSelected:
                                        _activePreset == _RangePreset.surah,
                                    onTap: () => setState(_applySurahPreset),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              _RangeSelectorCard(
                                label: l10n.rangeFrom,
                                icon: Icons.play_arrow_rounded,
                                surah: _startSurah,
                                ayah: _startAyah,
                                minSurah: 1,
                                minAyah: 1,
                                isArabic: isArabic,
                                onSurahChanged: (s) {
                                  setState(() {
                                    _startSurah = s;
                                    _startAyah = 1;
                                    _activePreset = _RangePreset.custom;
                                    _normalizeRange(changedStart: true);
                                  });
                                },
                                onAyahChanged: (a) => setState(() {
                                  _startAyah = a;
                                  _activePreset = _RangePreset.custom;
                                  _normalizeRange(changedStart: true);
                                }),
                              ),
                              const SizedBox(height: 8),
                              _RangeSelectorCard(
                                label: l10n.rangeTo,
                                icon: Icons.flag_rounded,
                                surah: _endSurah,
                                ayah: _endAyah,
                                minSurah: _startSurah,
                                minAyah: _endSurah == _startSurah
                                    ? _startAyah
                                    : 1,
                                isArabic: isArabic,
                                onSurahChanged: (s) {
                                  setState(() {
                                    _endSurah = s;
                                    _endAyah = getVerseCount(s);
                                    _activePreset = _RangePreset.custom;
                                    _normalizeRange(changedStart: false);
                                  });
                                },
                                onAyahChanged: (a) => setState(() {
                                  _endAyah = a;
                                  _activePreset = _RangePreset.custom;
                                  _normalizeRange(changedStart: false);
                                }),
                              ),
                              const SizedBox(height: 16),

                              // Options cards
                              _CustomOptionCard(
                                icon: Icons.repeat_one_rounded,
                                title: l10n.verseRepeat,
                                valueLabel: '${_verseRepeat}x',
                                canDecrement: _verseRepeat > 1,
                                canIncrement: _verseRepeat < 99,
                                onDecrement: () =>
                                    setState(() => _verseRepeat--),
                                onIncrement: () =>
                                    setState(() => _verseRepeat++),
                                onValueTap: () => _promptCustomNumber(
                                  title: l10n.verseRepeat,
                                  hint: l10n.exampleHint('7'),
                                  currentValue: _verseRepeat,
                                  minValue: 1,
                                  maxValue: 99,
                                  presets: const [1, 2, 3, 5, 7, 10],
                                  presetLabel: (v) => '${v}x',
                                  onSaved: (v) =>
                                      setState(() => _verseRepeat = v),
                                ),
                              ),
                              const SizedBox(height: 8),
                              _CustomOptionCard(
                                icon: Icons.repeat_rounded,
                                title: l10n.rangeRepeat,
                                valueLabel: _rangeRepeat == -1
                                    ? '∞'
                                    : '${_rangeRepeat}x',
                                canDecrement: _rangeRepeat > 1,
                                canIncrement:
                                    _rangeRepeat >= 1 && _rangeRepeat < 99,
                                onDecrement: () =>
                                    setState(() => _rangeRepeat--),
                                onIncrement: () => setState(() {
                                  if (_rangeRepeat == -1) {
                                    _rangeRepeat = 1;
                                  } else {
                                    _rangeRepeat++;
                                  }
                                }),
                                extraTrailing: _InfiniteToggleChip(
                                  isActive: _rangeRepeat == -1,
                                  onTap: () => setState(() {
                                    _rangeRepeat =
                                        _rangeRepeat == -1 ? 1 : -1;
                                  }),
                                ),
                                onValueTap: () => _promptCustomNumber(
                                  title: l10n.rangeRepeat,
                                  hint: l10n.exampleHint('4'),
                                  currentValue:
                                      _rangeRepeat > 0 ? _rangeRepeat : 1,
                                  minValue: 1,
                                  maxValue: 99,
                                  presets: const [1, 2, 3, 5, 10],
                                  presetLabel: (v) => '${v}x',
                                  onSaved: (v) =>
                                      setState(() => _rangeRepeat = v),
                                ),
                              ),
                              const SizedBox(height: 8),
                              _CustomOptionCard(
                                icon: Icons.pause_circle_outline_rounded,
                                title: l10n.pauseBetweenAyahs,
                                valueLabel: _verseGapSeconds == 0
                                    ? l10n.noneOption
                                    : '${_verseGapSeconds}s',
                                canDecrement: _verseGapSeconds > 0,
                                canIncrement: _verseGapSeconds < 120,
                                onDecrement: () =>
                                    setState(() => _verseGapSeconds--),
                                onIncrement: () =>
                                    setState(() => _verseGapSeconds++),
                                onValueTap: () => _promptCustomNumber(
                                  title: l10n.pauseSecondsTitle,
                                  hint: l10n.exampleHint('8'),
                                  currentValue: _verseGapSeconds,
                                  minValue: 0,
                                  maxValue: 120,
                                  presets: const [0, 1, 2, 3, 5, 10],
                                  presetLabel: (v) =>
                                      v == 0 ? l10n.noneOption : '${v}s',
                                  onSaved: (v) =>
                                      setState(() => _verseGapSeconds = v),
                                ),
                              ),
                              const SizedBox(height: 8),
                              _CustomOptionCard(
                                icon: Icons.bedtime_outlined,
                                title: l10n.sleepTimer,
                                valueLabel: _sleepTimerMinutes == 0
                                    ? l10n.offOption
                                    : '${_sleepTimerMinutes}m',
                                canDecrement: _sleepTimerMinutes >= 5,
                                canIncrement: _sleepTimerMinutes < 240,
                                onDecrement: () => setState(() {
                                  _sleepTimerMinutes =
                                      (_sleepTimerMinutes - 5).clamp(0, 240);
                                }),
                                onIncrement: () => setState(() {
                                  _sleepTimerMinutes =
                                      (_sleepTimerMinutes + 5).clamp(0, 240);
                                }),
                                onValueTap: () => _promptCustomNumber(
                                  title: l10n.sleepTimerMinTitle,
                                  hint: l10n.exampleHint('20'),
                                  currentValue: _sleepTimerMinutes,
                                  minValue: 0,
                                  maxValue: 240,
                                  presets: const [0, 5, 10, 15, 30, 45, 60],
                                  presetLabel: (v) =>
                                      v == 0 ? l10n.offOption : '${v}m',
                                  onSaved: (v) =>
                                      setState(() => _sleepTimerMinutes = v),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      // Pinned Footer Action
                      Padding(
                        padding: EdgeInsets.fromLTRB(
                          14,
                          6,
                          14,
                          isCompact ? 12 : 14,
                        ),
                        child: SizedBox(
                          width: double.infinity,
                          child: Container(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(16),
                              gradient: LinearGradient(
                                colors: [
                                  scheme.primary,
                                  scheme.primary.withValues(alpha: 0.85),
                                ],
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: scheme.primary.withValues(alpha: 0.3),
                                  blurRadius: 14,
                                  offset: const Offset(0, 5),
                                ),
                              ],
                            ),
                            child: FilledButton.icon(
                              style: FilledButton.styleFrom(
                                backgroundColor: Colors.transparent,
                                shadowColor: Colors.transparent,
                                padding: EdgeInsets.symmetric(
                                  vertical: isCompact ? 12 : 14,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                ),
                              ),
                              onPressed: () async {
                                final cfg = RecitationPlaybackConfig(
                                  startSurah: _startSurah,
                                  startAyah: _startAyah,
                                  endSurah: _endSurah,
                                  endAyah: _endAyah,
                                  verseRepeat: _verseRepeat,
                                  rangeRepeat: _rangeRepeat,
                                  verseGapSeconds: _verseGapSeconds,
                                  sleepTimerMinutes: _sleepTimerMinutes,
                                );
                                Navigator.pop(context);
                                await _audio.playRange(cfg);
                              },
                              icon: const Icon(Icons.play_arrow_rounded),
                              label: Text(
                                l10n.startRecitationNow,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 14.5,
                                ),
                              ),
                            ),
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

class _PresetChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _PresetChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
        decoration: BoxDecoration(
          color: isSelected
              ? scheme.primary
              : scheme.primary.withValues(alpha: 0.10),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected
                ? scheme.primary
                : scheme.primary.withValues(alpha: 0.24),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.w700,
            color: isSelected ? scheme.onPrimary : scheme.primary,
          ),
        ),
      ),
    );
  }
}

class _ReciterDropdownField extends StatelessWidget {
  final ReciterModel selected;
  final bool isArabic;
  final ValueChanged<ReciterModel?> onChanged;

  const _ReciterDropdownField({
    required this.selected,
    required this.isArabic,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
      decoration: BoxDecoration(
        color: scheme.primary.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: scheme.primary.withValues(alpha: 0.24)),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<ReciterModel>(
          value: selected,
          isExpanded: true,
          borderRadius: BorderRadius.circular(20),
          itemHeight: 52,
          selectedItemBuilder: (context) {
            return TalqeenAudioUtils.reciters.map((r) {
              return Row(
                children: [
                  CircleAvatar(
                    radius: 14,
                    backgroundImage: AssetImage(r.imageAsset),
                    backgroundColor: scheme.primary.withValues(alpha: 0.14),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      '${r.localizedName(isArabic)} • ${r.localizedMushafType(isArabic)}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              );
            }).toList();
          },
          items: TalqeenAudioUtils.reciters.map((r) {
            return DropdownMenuItem<ReciterModel>(
              value: r,
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 16,
                    backgroundImage: AssetImage(r.imageAsset),
                    backgroundColor: scheme.primary.withValues(alpha: 0.14),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          r.localizedName(isArabic),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          '${r.localizedMushafType(isArabic)} • ${isArabic ? r.rewayaAr : r.rewayaEn}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 10.5,
                            color: scheme.onSurface.withValues(alpha: 0.65),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }
}

class _RangeSelectorCard extends StatelessWidget {
  final String label;
  final IconData icon;
  final int surah;
  final int ayah;
  final int minSurah;
  final int minAyah;
  final bool isArabic;
  final ValueChanged<int> onSurahChanged;
  final ValueChanged<int> onAyahChanged;

  const _RangeSelectorCard({
    required this.label,
    required this.icon,
    required this.surah,
    required this.ayah,
    required this.minSurah,
    required this.minAyah,
    required this.isArabic,
    required this.onSurahChanged,
    required this.onAyahChanged,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final verseCount = getVerseCount(surah);
    final safeAyah = ayah.clamp(1, verseCount);
    final surahName = isArabic
        ? getSurahNameArabic(surah)
        : getSurahName(surah);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: scheme.onSurface.withValues(alpha: 0.04),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: scheme.onSurface.withValues(alpha: 0.10)),
      ),
      child: Row(
        children: [
          Container(
            width: 62,
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
            decoration: BoxDecoration(
              color: scheme.primary.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, size: 14, color: scheme.primary),
                const SizedBox(width: 4),
                Text(
                  label,
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 12,
                    color: scheme.primary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: () async {
                final picked = await _showSurahPicker(
                  context,
                  currentSurah: surah,
                  minSurah: minSurah,
                  isArabic: isArabic,
                );
                if (picked != null) onSurahChanged(picked);
              },
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: scheme.surface.withValues(alpha: 0.72),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: scheme.onSurface.withValues(alpha: 0.10),
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        '$surah. $surahName',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    Icon(
                      Icons.keyboard_arrow_down_rounded,
                      size: 18,
                      color: scheme.onSurfaceVariant,
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Container(
            decoration: BoxDecoration(
              color: scheme.surface.withValues(alpha: 0.72),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: scheme.onSurface.withValues(alpha: 0.10),
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _StepperIconButton(
                  icon: Icons.remove_rounded,
                  enabled: safeAyah > minAyah,
                  onTap: () => onAyahChanged(safeAyah - 1),
                ),
                InkWell(
                  borderRadius: BorderRadius.circular(8),
                  onTap: () async {
                    final picked = await _showAyahPicker(
                      context,
                      surah: surah,
                      currentAyah: safeAyah,
                      minAyah: minAyah,
                      verseCount: verseCount,
                      isArabic: isArabic,
                    );
                    if (picked != null) onAyahChanged(picked);
                  },
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 8,
                    ),
                    child: Text(
                      S.of(context).ayahNumber(safeAyah),
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: scheme.primary,
                      ),
                    ),
                  ),
                ),
                _StepperIconButton(
                  icon: Icons.add_rounded,
                  enabled: safeAyah < verseCount,
                  onTap: () => onAyahChanged(safeAyah + 1),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<int?> _showSurahPicker(
    BuildContext context, {
    required int currentSurah,
    required int minSurah,
    required bool isArabic,
  }) {
    return showDialog<int>(
      context: context,
      builder: (ctx) {
        String query = '';
        return StatefulBuilder(
          builder: (ctx, setDialogState) {
            final scheme = Theme.of(ctx).colorScheme;
            final list = List.generate(totalSurahCount, (i) => i + 1).where((s) {
              if (s < minSurah) return false;
              if (query.trim().isEmpty) return true;
              final q = query.trim().toLowerCase();
              return getSurahNameArabic(s).contains(q) ||
                  getSurahName(s).toLowerCase().contains(q) ||
                  '$s'.contains(q);
            }).toList();

            return Dialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
              ),
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: 420,
                  maxHeight: 520,
                ),
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
                      child: TextField(
                        autofocus: true,
                        onChanged: (v) => setDialogState(() => query = v),
                        decoration: InputDecoration(
                          hintText: S.of(ctx).searchSurahHint,
                          prefixIcon: const Icon(Icons.search_rounded),
                          filled: true,
                          fillColor: scheme.surfaceContainerHighest.withValues(
                            alpha: 0.45,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      ),
                    ),
                    Expanded(
                      child: ListView.builder(
                        itemCount: list.length,
                        itemBuilder: (_, index) {
                          final s = list[index];
                          final selected = s == currentSurah;
                          return ListTile(
                            selected: selected,
                            leading: CircleAvatar(
                              radius: 16,
                              backgroundColor: selected
                                  ? scheme.primary
                                  : scheme.primary.withValues(alpha: 0.12),
                              child: Text(
                                '$s',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: selected
                                      ? scheme.onPrimary
                                      : scheme.primary,
                                ),
                              ),
                            ),
                            title: Text(
                              isArabic
                                  ? getSurahNameArabic(s)
                                  : getSurahName(s),
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            trailing: Text(
                              S.of(ctx).quranAyahsCount(getVerseCount(s)),
                              style: TextStyle(
                                fontSize: 12,
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                            onTap: () => Navigator.pop(ctx, s),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Future<int?> _showAyahPicker(
    BuildContext context, {
    required int surah,
    required int currentAyah,
    required int minAyah,
    required int verseCount,
    required bool isArabic,
  }) {
    final surahTitle = isArabic
        ? getSurahNameArabic(surah)
        : getSurahName(surah);
    return showDialog<int>(
      context: context,
      builder: (_) => _AudioAyahPickerDialog(
        surahTitle: surahTitle,
        currentAyah: currentAyah,
        minAyah: minAyah,
        verseCount: verseCount,
      ),
    );
  }
}

class _CustomNumberDialog extends StatefulWidget {
  final String title;
  final String hint;
  final String initialText;
  final int currentValue;
  final int minValue;
  final int maxValue;
  final List<int> presets;
  final String Function(int) presetLabel;

  const _CustomNumberDialog({
    required this.title,
    required this.hint,
    required this.initialText,
    required this.currentValue,
    required this.minValue,
    required this.maxValue,
    required this.presets,
    required this.presetLabel,
  });

  @override
  State<_CustomNumberDialog> createState() => _CustomNumberDialogState();
}

class _CustomNumberDialogState extends State<_CustomNumberDialog> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialText);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final scheme = Theme.of(context).colorScheme;

    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      title: Text(
        widget.title,
        style: const TextStyle(fontWeight: FontWeight.w700),
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: widget.presets.map((v) {
              final selected = v == widget.currentValue;
              return ChoiceChip(
                showCheckmark: false,
                label: Text(widget.presetLabel(v)),
                selected: selected,
                selectedColor: scheme.primary,
                labelStyle: TextStyle(
                  fontWeight: FontWeight.w700,
                  color: selected ? scheme.onPrimary : scheme.onSurface,
                ),
                onSelected: (_) => Navigator.pop(context, v),
              );
            }).toList(),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _controller,
            autofocus: true,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            decoration: InputDecoration(
              labelText: s.customValue,
              hintText: widget.hint,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            onSubmitted: (val) {
              final parsed = int.tryParse(val.trim());
              if (parsed != null) {
                Navigator.pop(
                  context,
                  parsed.clamp(widget.minValue, widget.maxValue),
                );
              }
            },
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(s.cancelAction),
        ),
        FilledButton(
          onPressed: () {
            final parsed = int.tryParse(_controller.text.trim());
            if (parsed != null) {
              Navigator.pop(
                context,
                parsed.clamp(widget.minValue, widget.maxValue),
              );
            }
          },
          child: Text(s.applyAction),
        ),
      ],
    );
  }
}

class _AudioAyahPickerDialog extends StatefulWidget {
  final String surahTitle;
  final int currentAyah;
  final int minAyah;
  final int verseCount;

  const _AudioAyahPickerDialog({
    required this.surahTitle,
    required this.currentAyah,
    required this.minAyah,
    required this.verseCount,
  });

  @override
  State<_AudioAyahPickerDialog> createState() => _AudioAyahPickerDialogState();
}

class _AudioAyahPickerDialogState extends State<_AudioAyahPickerDialog> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: '${widget.currentAyah}');
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = S.of(context);
    final scheme = Theme.of(context).colorScheme;

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 380, maxHeight: 480),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Text(
                '${widget.surahTitle} • ${l10n.selectAyahTitle}',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      keyboardType: TextInputType.number,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                      ],
                      decoration: InputDecoration(
                        isDense: true,
                        hintText: l10n.enterAyahRangeHint(
                          widget.minAyah,
                          widget.verseCount,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onSubmitted: (val) {
                        final parsed = int.tryParse(val.trim());
                        if (parsed != null) {
                          Navigator.pop(
                            context,
                            parsed.clamp(widget.minAyah, widget.verseCount),
                          );
                        }
                      },
                    ),
                  ),
                  const SizedBox(width: 8),
                  FilledButton(
                    onPressed: () {
                      final parsed = int.tryParse(_controller.text.trim());
                      if (parsed != null) {
                        Navigator.pop(
                          context,
                          parsed.clamp(widget.minAyah, widget.verseCount),
                        );
                      }
                    },
                    child: Text(l10n.goAction),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Expanded(
                child: GridView.builder(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 5,
                    mainAxisSpacing: 8,
                    crossAxisSpacing: 8,
                  ),
                  itemCount: widget.verseCount,
                  itemBuilder: (_, index) {
                    final a = index + 1;
                    final selected = a == widget.currentAyah;
                    final disabled = a < widget.minAyah;
                    return InkWell(
                      borderRadius: BorderRadius.circular(12),
                      onTap: disabled ? null : () => Navigator.pop(context, a),
                      child: Container(
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: disabled
                              ? scheme.onSurface.withValues(alpha: 0.04)
                              : selected
                                  ? scheme.primary
                                  : scheme.primary.withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: disabled
                                ? scheme.onSurface.withValues(alpha: 0.08)
                                : selected
                                    ? scheme.primary
                                    : scheme.primary.withValues(alpha: 0.18),
                          ),
                        ),
                        child: Text(
                          '$a',
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            color: disabled
                                ? scheme.onSurface.withValues(alpha: 0.28)
                                : selected
                                    ? scheme.onPrimary
                                    : scheme.onSurface,
                          ),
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
}

class _StepperIconButton extends StatelessWidget {
  final IconData icon;
  final bool enabled;
  final VoidCallback onTap;

  const _StepperIconButton({
    required this.icon,
    required this.enabled,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return InkWell(
      borderRadius: BorderRadius.circular(10),
      onTap: enabled ? onTap : null,
      child: Padding(
        padding: const EdgeInsets.all(6),
        child: Icon(
          icon,
          size: 16,
          color: enabled
              ? scheme.primary
              : scheme.onSurface.withValues(alpha: 0.25),
        ),
      ),
    );
  }
}

class _CustomOptionCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String valueLabel;
  final bool canDecrement;
  final bool canIncrement;
  final VoidCallback onDecrement;
  final VoidCallback onIncrement;
  final VoidCallback onValueTap;
  final Widget? extraTrailing;

  const _CustomOptionCard({
    required this.icon,
    required this.title,
    required this.valueLabel,
    required this.canDecrement,
    required this.canIncrement,
    required this.onDecrement,
    required this.onIncrement,
    required this.onValueTap,
    this.extraTrailing,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
      decoration: BoxDecoration(
        color: scheme.onSurface.withValues(alpha: 0.035),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: scheme.onSurface.withValues(alpha: 0.09)),
      ),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: scheme.primary.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 18, color: scheme.primary),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              title,
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w700,
                color: scheme.onSurface,
              ),
            ),
          ),
          if (extraTrailing != null) ...[
            extraTrailing!,
            const SizedBox(width: 6),
          ],
          Container(
            decoration: BoxDecoration(
              color: scheme.surface.withValues(alpha: 0.78),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: scheme.primary.withValues(alpha: 0.22),
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _StepperIconButton(
                  icon: Icons.remove_rounded,
                  enabled: canDecrement,
                  onTap: onDecrement,
                ),
                InkWell(
                  borderRadius: BorderRadius.circular(10),
                  onTap: onValueTap,
                  child: Container(
                    constraints: const BoxConstraints(minWidth: 56),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 7,
                    ),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: scheme.primary.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      valueLabel,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        color: scheme.primary,
                      ),
                    ),
                  ),
                ),
                _StepperIconButton(
                  icon: Icons.add_rounded,
                  enabled: canIncrement,
                  onTap: onIncrement,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _InfiniteToggleChip extends StatelessWidget {
  final bool isActive;
  final VoidCallback onTap;

  const _InfiniteToggleChip({
    required this.isActive,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        width: 36,
        height: 36,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: isActive
              ? scheme.primary
              : scheme.primary.withValues(alpha: 0.10),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isActive
                ? scheme.primary
                : scheme.primary.withValues(alpha: 0.24),
          ),
        ),
        child: Text(
          '∞',
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w800,
            color: isActive ? scheme.onPrimary : scheme.primary,
          ),
        ),
      ),
    );
  }
}
