import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:halaqa/core/theme/theme.dart';
import 'package:halaqa/generated/l10n.dart';
import 'package:qcf_quran_plus/qcf_quran_plus.dart';

enum _TasmeePreset { ayah, page, surah, custom }

/// Configuration chosen by the user before starting a Tasmee' session.
class TasmeeConfigResult {
  final int startSurah;
  final int startAyah;
  final int endSurah;
  final int endAyah;
  final bool hideWords;
  final bool tajweedCheck;

  const TasmeeConfigResult({
    required this.startSurah,
    required this.startAyah,
    required this.endSurah,
    required this.endAyah,
    required this.hideWords,
    required this.tajweedCheck,
  });
}

/// Frosted-glass dialog shown when tapping Tasmee' so the user can choose
/// the exact Surah/Ayah range, Hide Words mode, and Tajweed checking.
class TasmeeConfigDialog extends StatefulWidget {
  final int initialPageNumber;
  final int? initialStartSurah;
  final int? initialStartAyah;

  const TasmeeConfigDialog({
    super.key,
    required this.initialPageNumber,
    this.initialStartSurah,
    this.initialStartAyah,
  });

  static Future<TasmeeConfigResult?> show(
    BuildContext context, {
    required int currentPageNumber,
    int? initialStartSurah,
    int? initialStartAyah,
  }) {
    return showDialog<TasmeeConfigResult>(
      context: context,
      builder: (_) => TasmeeConfigDialog(
        initialPageNumber: currentPageNumber,
        initialStartSurah: initialStartSurah,
        initialStartAyah: initialStartAyah,
      ),
    );
  }

  @override
  State<TasmeeConfigDialog> createState() => _TasmeeConfigDialogState();
}

class _TasmeeConfigDialogState extends State<TasmeeConfigDialog> {
  late int _startSurah;
  late int _startAyah;
  late int _endSurah;
  late int _endAyah;
  bool _hideWords = true;
  bool _tajweedCheck = false;
  _TasmeePreset _preset = _TasmeePreset.page;

  @override
  void initState() {
    super.initState();
    if (widget.initialStartSurah != null && widget.initialStartAyah != null) {
      _startSurah = widget.initialStartSurah!.clamp(1, totalSurahCount);
      _startAyah = widget.initialStartAyah!.clamp(
        1,
        getVerseCount(_startSurah),
      );
      _applyAyahPreset();
    } else {
      _applyPagePreset();
    }
  }

  void _applyPagePreset() {
    final data = getPageData(widget.initialPageNumber.clamp(1, 604));
    if (data.isNotEmpty) {
      final first = data.first;
      final last = data.last;
      _startSurah = (first['surah'] as num?)?.toInt() ?? 1;
      _startAyah = (first['start'] as num?)?.toInt() ?? 1;
      _endSurah = (last['surah'] as num?)?.toInt() ?? _startSurah;
      _endAyah = (last['end'] as num?)?.toInt() ?? getVerseCount(_endSurah);
    } else {
      _startSurah = 1;
      _startAyah = 1;
      _endSurah = 1;
      _endAyah = getVerseCount(1);
    }
    _preset = _TasmeePreset.page;
  }

  void _applySurahPreset() {
    _startAyah = 1;
    _endSurah = _startSurah;
    _endAyah = getVerseCount(_startSurah);
    _preset = _TasmeePreset.surah;
  }

  void _applyAyahPreset() {
    _endSurah = _startSurah;
    _endAyah = _startAyah;
    _preset = _TasmeePreset.ayah;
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

  int _totalAyahs() {
    if (_startSurah == _endSurah) {
      return (_endAyah - _startAyah + 1).clamp(1, 300);
    }
    int total = getVerseCount(_startSurah) - _startAyah + 1;
    for (int s = _startSurah + 1; s < _endSurah; s++) {
      total += getVerseCount(s);
    }
    total += _endAyah;
    return total;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = S.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: 480,
          maxHeight: MediaQuery.sizeOf(context).height * 0.80,
        ),
        child: GlassSurface(
          radius: 28,
          blurSigma: 8,
          tintOpacity: 1.05,
          child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Header
                    Container(
                      padding: const EdgeInsets.fromLTRB(18, 14, 10, 14),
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
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: scheme.primary.withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(
                              Icons.mic_rounded,
                              color: scheme.primary,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  l10n.tasmeeConfigTitle,
                                  style: theme.textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                Text(
                                  l10n.tasmeeConfigSubtitle,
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
                    ),

                    Padding(
                      padding: const EdgeInsets.all(18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Wrap(
                            alignment: WrapAlignment.spaceBetween,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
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
                                      l10n.quranAyahsCount(_totalAyahs()),
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w700,
                                        color: scheme.primary,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              Wrap(
                                spacing: 5,
                                runSpacing: 5,
                                children: [
                                  _PresetPill(
                                    label: l10n.presetAyah,
                                    selected: _preset == _TasmeePreset.ayah,
                                    onTap: () => setState(_applyAyahPreset),
                                  ),
                                  _PresetPill(
                                    label: l10n.presetPage,
                                    selected: _preset == _TasmeePreset.page,
                                    onTap: () => setState(_applyPagePreset),
                                  ),
                                  _PresetPill(
                                    label: l10n.presetSurah,
                                    selected: _preset == _TasmeePreset.surah,
                                    onTap: () => setState(_applySurahPreset),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          _RangeRow(
                            label: l10n.rangeFrom,
                            surah: _startSurah,
                            ayah: _startAyah,
                            minSurah: 1,
                            minAyah: 1,
                            isArabic: isArabic,
                            onSurahChanged: (s) {
                              setState(() {
                                _startSurah = s;
                                _startAyah = 1;
                                _preset = _TasmeePreset.custom;
                                _normalizeRange(changedStart: true);
                              });
                            },
                            onAyahChanged: (a) {
                              setState(() {
                                _startAyah = a;
                                _preset = _TasmeePreset.custom;
                                _normalizeRange(changedStart: true);
                              });
                            },
                          ),
                          const SizedBox(height: 8),
                          _RangeRow(
                            label: l10n.rangeTo,
                            surah: _endSurah,
                            ayah: _endAyah,
                            minSurah: _startSurah,
                            minAyah: _endSurah == _startSurah ? _startAyah : 1,
                            isArabic: isArabic,
                            onSurahChanged: (s) {
                              setState(() {
                                _endSurah = s;
                                _endAyah = getVerseCount(s);
                                _preset = _TasmeePreset.custom;
                                _normalizeRange(changedStart: false);
                              });
                            },
                            onAyahChanged: (a) {
                              setState(() {
                                _endAyah = a;
                                _preset = _TasmeePreset.custom;
                                _normalizeRange(changedStart: false);
                              });
                            },
                          ),
                          const SizedBox(height: 14),

                          // Switches
                          Container(
                            decoration: BoxDecoration(
                              color: scheme.onSurface.withValues(alpha: 0.035),
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(
                                color: scheme.onSurface.withValues(alpha: 0.08),
                              ),
                            ),
                            child: Material(
                              type: MaterialType.transparency,
                              child: Column(
                                children: [
                                SwitchListTile(
                                  value: _hideWords,
                                  onChanged: (v) =>
                                      setState(() => _hideWords = v),
                                  secondary: Icon(
                                    Icons.visibility_off_rounded,
                                    color: scheme.primary,
                                  ),
                                  title: Text(
                                    l10n.hideWordsAction,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 14,
                                    ),
                                  ),
                                ),
                                Divider(
                                  height: 1,
                                  color: scheme.onSurface.withValues(
                                    alpha: 0.08,
                                  ),
                                ),
                                SwitchListTile(
                                  value: _tajweedCheck,
                                  onChanged: (v) =>
                                      setState(() => _tajweedCheck = v),
                                  secondary: Icon(
                                    Icons.gavel_rounded,
                                    color: scheme.primary,
                                  ),
                                  title: Text(
                                    l10n.tajweedCheckEnabled,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 14,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            ),
                          ),
                          const SizedBox(height: 18),
                          FilledButton.icon(
                            style: FilledButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                            ),
                            onPressed: () {
                              Navigator.pop(
                                context,
                                TasmeeConfigResult(
                                  startSurah: _startSurah,
                                  startAyah: _startAyah,
                                  endSurah: _endSurah,
                                  endAyah: _endAyah,
                                  hideWords: _hideWords,
                                  tajweedCheck: _tajweedCheck,
                                ),
                              );
                            },
                            icon: const Icon(Icons.mic_rounded),
                            label: Text(
                              l10n.startTasmeeNow,
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 15,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
  }
}

class _PresetPill extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _PresetPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: selected
              ? scheme.primary
              : scheme.primary.withValues(alpha: 0.10),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.w700,
            color: selected ? scheme.onPrimary : scheme.primary,
          ),
        ),
      ),
    );
  }
}

class _RangeRow extends StatelessWidget {
  final String label;
  final int surah;
  final int ayah;
  final int minSurah;
  final int minAyah;
  final bool isArabic;
  final ValueChanged<int> onSurahChanged;
  final ValueChanged<int> onAyahChanged;

  const _RangeRow({
    required this.label,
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
    final l10n = S.of(context);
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
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: scheme.onSurface.withValues(alpha: 0.09)),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            padding: const EdgeInsets.symmetric(vertical: 7),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: scheme.primary.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              label,
              style: TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 12,
                color: scheme.primary,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: InkWell(
              borderRadius: BorderRadius.circular(10),
              onTap: () async {
                final picked = await _pickSurah(context, minSurah, isArabic);
                if (picked != null) onSurahChanged(picked);
              },
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: scheme.surface.withValues(alpha: 0.72),
                  borderRadius: BorderRadius.circular(10),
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
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                InkWell(
                  borderRadius: BorderRadius.circular(8),
                  onTap: safeAyah > minAyah
                      ? () => onAyahChanged(safeAyah - 1)
                      : null,
                  child: Padding(
                    padding: const EdgeInsets.all(6),
                    child: Icon(
                      Icons.remove_rounded,
                      size: 16,
                      color: safeAyah > minAyah
                          ? scheme.primary
                          : scheme.onSurface.withValues(alpha: 0.25),
                    ),
                  ),
                ),
                InkWell(
                  borderRadius: BorderRadius.circular(8),
                  onTap: () async {
                    final picked = await _pickAyah(
                      context,
                      surah,
                      safeAyah,
                      minAyah,
                      verseCount,
                    );
                    if (picked != null) onAyahChanged(picked);
                  },
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 7,
                    ),
                    child: Text(
                      l10n.ayahNumber(safeAyah),
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: scheme.primary,
                      ),
                    ),
                  ),
                ),
                InkWell(
                  borderRadius: BorderRadius.circular(8),
                  onTap: safeAyah < verseCount
                      ? () => onAyahChanged(safeAyah + 1)
                      : null,
                  child: Padding(
                    padding: const EdgeInsets.all(6),
                    child: Icon(
                      Icons.add_rounded,
                      size: 16,
                      color: safeAyah < verseCount
                          ? scheme.primary
                          : scheme.onSurface.withValues(alpha: 0.25),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<int?> _pickSurah(BuildContext context, int minSurah, bool isArabic) {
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
                borderRadius: BorderRadius.circular(22),
              ),
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: 400,
                  maxHeight: 480,
                ),
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(14, 14, 14, 8),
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
                        itemBuilder: (_, idx) {
                          final s = list[idx];
                          return ListTile(
                            leading: CircleAvatar(
                              radius: 15,
                              backgroundColor: scheme.primary.withValues(
                                alpha: 0.12,
                              ),
                              child: Text(
                                '$s',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: scheme.primary,
                                ),
                              ),
                            ),
                            title: Text(
                              isArabic
                                  ? getSurahNameArabic(s)
                                  : getSurahName(s),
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

  Future<int?> _pickAyah(
    BuildContext context,
    int surah,
    int currentAyah,
    int minAyah,
    int verseCount,
  ) {
    return showDialog<int>(
      context: context,
      builder: (_) => _TasmeeAyahInputDialog(
        currentAyah: currentAyah,
        minAyah: minAyah,
        verseCount: verseCount,
      ),
    );
  }
}

class _TasmeeAyahInputDialog extends StatefulWidget {
  final int currentAyah;
  final int minAyah;
  final int verseCount;

  const _TasmeeAyahInputDialog({
    required this.currentAyah,
    required this.minAyah,
    required this.verseCount,
  });

  @override
  State<_TasmeeAyahInputDialog> createState() => _TasmeeAyahInputDialogState();
}

class _TasmeeAyahInputDialogState extends State<_TasmeeAyahInputDialog> {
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

  void _submit(String raw) {
    final parsed = int.tryParse(raw.trim());
    if (parsed != null) {
      Navigator.pop(
        context,
        parsed.clamp(widget.minAyah, widget.verseCount),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = S.of(context);
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      title: Text(l10n.selectAyahTitle),
      content: TextField(
        controller: _controller,
        autofocus: true,
        keyboardType: TextInputType.number,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        decoration: InputDecoration(
          hintText: l10n.enterAyahRangeHint(widget.minAyah, widget.verseCount),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        onSubmitted: _submit,
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.cancelAction),
        ),
        FilledButton(
          onPressed: () => _submit(_controller.text),
          child: Text(l10n.goAction),
        ),
      ],
    );
  }
}

