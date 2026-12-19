import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:halaqa/core/helpers/show_message.dart';
import 'package:halaqa/features/quran/data/data/translate.dart';
import 'package:halaqa/features/quran/data/services/quran_voice_search_service.dart';
import 'package:halaqa/generated/l10n.dart';
import 'package:halaqa/router/app_router.dart';
import 'package:qcf_quran_plus/qcf_quran_plus.dart';

class _SearchHit {
  final int surah;
  final int ayah;
  final String text;
  final bool isTranslation;

  const _SearchHit({
    required this.surah,
    required this.ayah,
    required this.text,
    this.isTranslation = false,
  });
}

/// Talqeen-style Ayah Search screen supporting Arabic/English text search
/// and real-time voice search via `quran_tarteel`.
class QuranSearchView extends StatefulWidget {
  const QuranSearchView({super.key});

  @override
  State<QuranSearchView> createState() => _QuranSearchViewState();
}

class _QuranSearchViewState extends State<QuranSearchView> {
  final TextEditingController _controller = TextEditingController();
  Timer? _debounce;
  List<_SearchHit> _results = const [];
  bool _isSearching = false;
  String _query = '';

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _onQueryChanged(String value) {
    _debounce?.cancel();
    final trimmed = value.trim();
    if (trimmed.isEmpty) {
      setState(() {
        _query = '';
        _results = const [];
        _isSearching = false;
      });
      return;
    }

    _debounce = Timer(const Duration(milliseconds: 400), () {
      _performSearch(trimmed);
    });
  }

  void _performSearch(String query) {
    setState(() {
      _isSearching = true;
      _query = query;
    });

    final hits = <_SearchHit>[];
    final cleaned = normalise(query);
    if (cleaned.isNotEmpty) {
      final res = searchWords(cleaned);
      final occurrences = (res['occurences'] as int?) ?? 0;
      if (occurrences > 0 && res['result'] is List) {
        for (final raw in (res['result'] as List)) {
          if (raw is Map) {
            final s = (raw['sora'] as num?)?.toInt();
            final a = (raw['aya_no'] as num?)?.toInt();
            if (s != null && a != null) {
              hits.add(
                _SearchHit(
                  surah: s,
                  ayah: a,
                  text: getVerse(s, a, verseEndSymbol: true),
                ),
              );
            }
          }
        }
      }
    }

    // Search English translation if query contains Latin characters.
    if (RegExp(r'[a-zA-Z]').hasMatch(query)) {
      final qLower = query.toLowerCase();
      for (final entry in translateQuran.entries) {
        final s = int.tryParse(entry.key.toString());
        if (s == null || entry.value is! List) continue;
        final verses = entry.value as List;
        for (int i = 0; i < verses.length; i++) {
          final item = verses[i];
          if (item is Map) {
            final text = item['text']?.toString() ?? '';
            if (text.toLowerCase().contains(qLower)) {
              hits.add(
                _SearchHit(
                  surah: s,
                  ayah: i + 1,
                  text: text,
                  isTranslation: true,
                ),
              );
            }
          }
        }
      }
    }

    if (!mounted) return;
    setState(() {
      _results = hits;
      _isSearching = false;
    });
  }

  Future<void> _openVoiceSearch() async {
    await showDialog<void>(
      context: context,
      barrierDismissible: true,
      builder: (_) => const _VoiceSearchDialog(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = S.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.searchAyahTitle),
        centerTitle: true,
      ),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 820),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 8, 14, 6),
                child: Container(
                  clipBehavior: Clip.antiAlias,
                  decoration: BoxDecoration(
                    color: scheme.surfaceContainerLow,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: scheme.outlineVariant.withValues(alpha: 0.45),
                    ),
                  ),
                  child: TextField(
                    controller: _controller,
                    autofocus: true,
                    style: theme.textTheme.bodyMedium?.copyWith(fontSize: 13.5),
                    onChanged: _onQueryChanged,
                    decoration: InputDecoration(
                      hintText: l10n.searchAyahHint,
                      hintMaxLines: 1,
                      prefixIcon: Icon(
                        Icons.search_rounded,
                        size: 20,
                        color: scheme.primary,
                      ),
                      prefixIconConstraints: const BoxConstraints(
                        minWidth: 40,
                        minHeight: 40,
                      ),
                      suffixIconConstraints: const BoxConstraints(
                        minWidth: 40,
                        minHeight: 40,
                      ),
                      suffixIcon: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (_query.isNotEmpty)
                            IconButton(
                              constraints: const BoxConstraints(
                                minWidth: 36,
                                minHeight: 36,
                              ),
                              padding: EdgeInsets.zero,
                              iconSize: 19,
                              icon: const Icon(Icons.close_rounded),
                              onPressed: () {
                                _controller.clear();
                                _onQueryChanged('');
                              },
                            ),
                          IconButton(
                            constraints: const BoxConstraints(
                              minWidth: 36,
                              minHeight: 36,
                            ),
                            padding: EdgeInsets.zero,
                            tooltip: l10n.voiceSearchAction,
                            icon: Icon(
                              Icons.mic_rounded,
                              size: 20,
                              color: scheme.primary,
                            ),
                            onPressed: _openVoiceSearch,
                          ),
                        ],
                      ),
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 11,
                      ),
                    ),
                  ),
                ),
              ),
              if (_query.isNotEmpty && !_isSearching)
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 4,
                  ),
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: Text(
                      l10n.searchResultsCount(_results.length),
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: scheme.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              Expanded(
                child: _isSearching
                    ? const Center(child: CircularProgressIndicator())
                    : _query.isEmpty
                    ? LayoutBuilder(
                        builder: (context, constraints) {
                          return SingleChildScrollView(
                            padding: const EdgeInsets.all(20),
                            child: ConstrainedBox(
                              constraints: BoxConstraints(
                                minHeight: (constraints.maxHeight - 40).clamp(
                                  0.0,
                                  double.infinity,
                                ),
                              ),
                              child: Center(
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    InkWell(
                                      borderRadius: BorderRadius.circular(48),
                                      onTap: _openVoiceSearch,
                                      child: Container(
                                        padding: const EdgeInsets.all(18),
                                        decoration: BoxDecoration(
                                          color: scheme.primary.withValues(
                                            alpha: 0.12,
                                          ),
                                          shape: BoxShape.circle,
                                        ),
                                        child: Icon(
                                          Icons.mic_rounded,
                                          size: 40,
                                          color: scheme.primary,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 12),
                                    Text(
                                      l10n.startTypingToSearch,
                                      textAlign: TextAlign.center,
                                      style: theme.textTheme.bodyMedium
                                          ?.copyWith(
                                            fontSize: 13,
                                            color: scheme.onSurfaceVariant,
                                          ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      )
                    : _results.isEmpty
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(20),
                          child: Text(
                            l10n.noSearchResults,
                            textAlign: TextAlign.center,
                            style: theme.textTheme.bodyLarge?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                      )
                    : ListView.separated(
                        padding: EdgeInsets.fromLTRB(
                          14,
                          4,
                          14,
                          MediaQuery.paddingOf(context).bottom + 16,
                        ),
                        itemCount: _results.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 10),
                        itemBuilder: (context, index) {
                          final hit = _results[index];
                          final page = getPageNumber(hit.surah, hit.ayah);
                          final surahName = isArabic
                              ? getSurahNameArabic(hit.surah)
                              : getSurahName(hit.surah);

                          return Card(
                            elevation: 0,
                            color: scheme.surfaceContainerLow,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(18),
                              side: BorderSide(
                                color: scheme.outlineVariant.withValues(
                                  alpha: 0.4,
                                ),
                              ),
                            ),
                            child: InkWell(
                              borderRadius: BorderRadius.circular(18),
                              onTap: () {
                                context.push(
                                  AppRouter.kQuranPageRoute,
                                  extra: QuranPageRouteArgs(
                                    initialPageIndex: page - 1,
                                    highlightSurah: hit.surah,
                                    highlightAyah: hit.ayah,
                                  ),
                                );
                              },
                              child: Padding(
                                padding: const EdgeInsets.all(14),
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    Row(
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 10,
                                            vertical: 4,
                                          ),
                                          decoration: BoxDecoration(
                                            color: scheme.primary.withValues(
                                              alpha: 0.12,
                                            ),
                                            borderRadius: BorderRadius.circular(
                                              12,
                                            ),
                                          ),
                                          child: Text(
                                            '${l10n.surahName(surahName)} • ${l10n.ayahNumber(hit.ayah)}',
                                            style: TextStyle(
                                              fontSize: 12,
                                              fontWeight: FontWeight.w700,
                                              color: scheme.primary,
                                            ),
                                          ),
                                        ),
                                        const Spacer(),
                                        Text(
                                          l10n.quranPageLabel('$page'),
                                          style: theme.textTheme.labelSmall
                                              ?.copyWith(
                                                color: scheme.onSurfaceVariant,
                                              ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 10),
                                    Text(
                                      hit.text,
                                      textDirection: hit.isTranslation
                                          ? TextDirection.ltr
                                          : TextDirection.rtl,
                                      style: theme.textTheme.titleMedium
                                          ?.copyWith(height: 1.7),
                                    ),
                                  ],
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

class _VoiceSearchDialog extends StatefulWidget {
  const _VoiceSearchDialog();

  @override
  State<_VoiceSearchDialog> createState() => _VoiceSearchDialogState();
}

class _VoiceSearchDialogState extends State<_VoiceSearchDialog> {
  final QuranVoiceSearchService _service = QuranVoiceSearchService.instance;
  double? _downloadProgress;
  bool _preparing = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _start());
  }

  Future<void> _start() async {
    setState(() {
      _preparing = !_service.isModelReady;
    });

    await _service.startVoiceSearch(
      onModelProgress: (done, total) {
        if (!mounted || total <= 0) return;
        setState(() {
          _preparing = true;
          _downloadProgress = (done / total).clamp(0.0, 1.0);
        });
      },
      onMatchFound: (match) {
        if (!mounted) return;
        final page = getPageNumber(match.surah, match.ayah);
        Navigator.of(context).pop();
        context.push(
          AppRouter.kQuranPageRoute,
          extra: QuranPageRouteArgs(
            initialPageIndex: page - 1,
            highlightSurah: match.surah,
            highlightAyah: match.ayah,
          ),
        );
      },
      onError: (err) {
        if (!mounted) return;
        final msg = err == 'no_match' ? S.of(context).voiceSearchError : err;
        Navigator.of(context).pop();
        ShowMessage.error(msg);
      },
    );

    if (mounted) {
      setState(() => _preparing = false);
    }
  }

  @override
  void dispose() {
    _service.stopVoiceSearch();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = S.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      contentPadding: const EdgeInsets.all(24),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: scheme.primary.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.mic_rounded, size: 44, color: scheme.primary),
          ),
          const SizedBox(height: 18),
          Text(
            l10n.voiceSearchAction,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w800,
              color: scheme.primary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            _preparing ? l10n.voiceSearchPreparing : l10n.voiceSearchListening,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
          if (_preparing && _downloadProgress != null) ...[
            const SizedBox(height: 14),
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: LinearProgressIndicator(
                value: _downloadProgress,
                minHeight: 5,
              ),
            ),
          ],
          const SizedBox(height: 18),
          TextButton(
            onPressed: () async {
              await _service.stopVoiceSearch();
              if (context.mounted) Navigator.of(context).pop();
            },
            style: TextButton.styleFrom(foregroundColor: scheme.error),
            child: Text(l10n.cancelAction),
          ),
        ],
      ),
    );
  }
}

