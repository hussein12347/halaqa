import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:halaqa/core/helpers/hive_helper.dart';
import 'package:halaqa/core/helpers/show_message.dart';
import 'package:halaqa/features/quran/data/models/tasmee_error_model.dart';
import 'package:halaqa/features/quran/data/services/quran_tasmee_service.dart';
import 'package:halaqa/features/quran/data/services/talqeen_audio_player.dart';
import 'package:halaqa/features/quran/presentation/manger/quran/quran_cubit.dart';
import 'package:halaqa/features/quran/presentation/views/widgets/quran_page_view/aya_actions_dialog.dart';
import 'package:halaqa/features/quran/presentation/views/widgets/quran_page_view/audio_playback_config_sheet.dart';
import 'package:halaqa/features/quran/presentation/views/widgets/quran_page_view/ayah_note_dialog.dart';
import 'package:halaqa/features/quran/presentation/views/widgets/quran_page_view/ayah_tadabour_sheet.dart';
import 'package:halaqa/features/quran/presentation/views/widgets/quran_page_view/ayah_tafsir_sheet.dart';
import 'package:halaqa/features/quran/presentation/views/widgets/quran_page_view/hover_back_button.dart';
import 'package:halaqa/features/quran/presentation/views/widgets/quran_page_view/quran_glasses_bottom_bar.dart';
import 'package:halaqa/features/quran/presentation/views/widgets/quran_page_view/quran_top_bar.dart';
import 'package:halaqa/features/quran/presentation/views/widgets/quran_page_view/tasmee_active_bar.dart';
import 'package:halaqa/features/quran/presentation/views/widgets/quran_page_view/tasmee_config_dialog.dart';
import 'package:halaqa/features/quran/presentation/views/widgets/quran_page_view/tasmee_report_dialog.dart';
import 'package:halaqa/features/quran/presentation/views/widgets/quran_page_view/tasmee_word_error_dialog.dart';
import 'package:halaqa/generated/l10n.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:qcf_quran_plus/qcf_quran_plus.dart';

class QuranPageViewWidget extends StatelessWidget {
  final int? initialHighlightSurah;
  final int? initialHighlightAyah;

  const QuranPageViewWidget({
    super.key,
    this.initialHighlightSurah,
    this.initialHighlightAyah,
  });

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<QuranCubit, QuranState>(
      builder: (context, state) {
        if (state is QuranLoading || state is QuranInitial) {
          return const Center(child: CircularProgressIndicator());
        }

        if (state is QuranError) {
          return Center(child: Text(state.message));
        }

        if (state is QuranLoaded) {
          return _QuranPageContent(
            initialPageIndex: state.currentPageIndex,
            isTajweedMode: state.isTajweedMode,
            initialHighlightSurah: initialHighlightSurah,
            initialHighlightAyah: initialHighlightAyah,
          );
        }

        return const SizedBox.shrink();
      },
    );
  }
}

class _QuranPageContent extends StatefulWidget {
  final int initialPageIndex;
  final bool isTajweedMode;
  final int? initialHighlightSurah;
  final int? initialHighlightAyah;

  const _QuranPageContent({
    required this.initialPageIndex,
    required this.isTajweedMode,
    this.initialHighlightSurah,
    this.initialHighlightAyah,
  });

  @override
  State<_QuranPageContent> createState() => _QuranPageContentState();
}

class _QuranPageContentState extends State<_QuranPageContent> {
  late final PageController controller;
  final TalqeenAudioPlayer _audio = TalqeenAudioPlayer.instance;
  final QuranTasmeeService _tasmee = QuranTasmeeService.instance;
  int? _lastAudioPage;
  int? _lastTasmeePage;
  String? _lastTasmeeError;
  Timer? _searchHighlightTimer;

  @override
  void initState() {
    super.initState();
    unawaited(
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky),
    );
    controller = PageController(initialPage: widget.initialPageIndex);
    _audio.addListener(_onAudioChanged);
    _tasmee.addListener(_onTasmeeChanged);

    final hs = widget.initialHighlightSurah;
    final ha = widget.initialHighlightAyah;
    if (hs != null && ha != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        final cubit = context.read<QuranCubit>();
        final highlight = HighlightVerse(
          surah: hs,
          verseNumber: ha,
          page: getPageNumber(hs, ha),
          color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.30),
        );
        cubit.addHighlightVerse(highlight);
        _searchHighlightTimer = Timer(const Duration(seconds: 5), () {
          if (mounted) {
            cubit.removeHighlightVerse(highlight);
          }
        });
      });
    }
  }

  void _onAudioChanged() {
    if (!mounted) return;
    final s = _audio.currentSurah;
    final a = _audio.currentAyah;
    if (s != null && a != null) {
      final targetPage = getPageNumber(s, a);
      if (targetPage != _lastAudioPage) {
        _lastAudioPage = targetPage;
        final targetIndex = (targetPage - 1).clamp(0, 603);
        if (controller.hasClients && controller.page?.round() != targetIndex) {
          controller.animateToPage(
            targetIndex,
            duration: const Duration(milliseconds: 350),
            curve: Curves.easeOutCubic,
          );
        }
      }
    } else {
      _lastAudioPage = null;
    }
    setState(() {});
  }

  void _onTasmeeChanged() {
    if (!mounted) return;
    final err = _tasmee.errorMessage;
    if (err != null && err != _lastTasmeeError) {
      _lastTasmeeError = err;
      ShowMessage.error(err);
    } else if (err == null) {
      _lastTasmeeError = null;
    }

    final s = _tasmee.currentSurah;
    final a = _tasmee.currentAyah;
    if (_tasmee.isRecording && s != null && a != null) {
      final targetPage = getPageNumber(s, a);
      if (targetPage != _lastTasmeePage) {
        _lastTasmeePage = targetPage;
        final targetIndex = (targetPage - 1).clamp(0, 603);
        if (controller.hasClients && controller.page?.round() != targetIndex) {
          controller.animateToPage(
            targetIndex,
            duration: const Duration(milliseconds: 350),
            curve: Curves.easeOutCubic,
          );
        }
      }
    } else if (!_tasmee.isActive) {
      _lastTasmeePage = null;
      final report = _tasmee.consumePendingReport();
      if (report != null) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted) return;
          TasmeeReportDialog.show(
            context,
            report: report,
            onRetry: () {
              _tasmee.startTasmee(
                startSurah: report.startSurah,
                startAyah: report.startAyah,
                endSurah: report.endSurah,
                endAyah: report.endAyah,
                hideWords: _tasmee.hideWords,
                tajweedCheck: _tasmee.isTajweedCheck,
              );
            },
          );
        });
      }
    }
    setState(() {});
  }

  @override
  void dispose() {
    unawaited(SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge));
    _searchHighlightTimer?.cancel();
    _audio.removeListener(_onAudioChanged);
    _tasmee.removeListener(_onTasmeeChanged);
    controller.dispose();
    super.dispose();
  }

  bool isShowBottomBar = true;

  int _currentPageNumber(BuildContext context) {
    final cubitPage = context.read<QuranCubit>().currentPageIndex + 1;
    return cubitPage.clamp(1, 604);
  }

  @override
  Widget build(BuildContext context) {
    final currentPageNumber = _currentPageNumber(context);
    final cubit = context.watch<QuranCubit>();
    final baseHighlights = cubit.highlightVerses;
    final noteHighlights = cubit.notes.map(
      (n) => HighlightVerse(
        surah: n.surah,
        verseNumber: n.verse,
        page: getPageNumber(n.surah, n.verse),
        color: Color(n.color).withValues(alpha: 0.28),
      ),
    );
    final audioSurah = _audio.currentSurah;
    final audioAyah = _audio.currentAyah;
    final highlights = <HighlightVerse>[
      ...noteHighlights,
      ...baseHighlights,
      if (_audio.hasActiveSession && audioSurah != null && audioAyah != null)
        HighlightVerse(
          surah: audioSurah,
          verseNumber: audioAyah,
          page: getPageNumber(audioSurah, audioAyah),
          color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.24),
        ),
    ];

    Future<void> handleLongPress(
      int surah,
      int verse,
      LongPressStartDetails details,
    ) async {
      HapticFeedback.mediumImpact();
      final cubit = context.read<QuranCubit>();
      final page = getPageNumber(surah, verse);

      final highlight = HighlightVerse(
        surah: surah,
        verseNumber: verse,
        page: page,
        color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.22),
      );
      cubit.addHighlightVerse(highlight);

      try {
        final existingNotes = cubit.notesForAyah(surah, verse);
        final existingNote =
            existingNotes.isNotEmpty ? existingNotes.first : null;
        await AyahActionsDialog.show(
          context: context,
          surah: surah,
          verse: verse,
          position: details.globalPosition,
          hasNote: existingNote != null,
          onPlayAudio: () {
            AudioPlaybackConfigSheet.show(
              context,
              currentPageNumber: page,
              initialStartSurah: surah,
              initialStartAyah: verse,
            );
          },
          onTasmee: () async {
            final config = await TasmeeConfigDialog.show(
              context,
              currentPageNumber: page,
              initialStartSurah: surah,
              initialStartAyah: verse,
            );
            if (config == null) return;
            if (_audio.hasActiveSession) {
              await _audio.stop();
            }
            await _tasmee.startTasmee(
              startSurah: config.startSurah,
              startAyah: config.startAyah,
              endSurah: config.endSurah,
              endAyah: config.endAyah,
              hideWords: config.hideWords,
              tajweedCheck: config.tajweedCheck,
            );
          },
          onTafsir: () {
            AyahTafsirSheet.show(
              context,
              surah: surah,
              verse: verse,
            );
          },
          onTadabour: () {
            AyahTadabourSheet.show(
              context,
              surah: surah,
              verse: verse,
            );
          },
          onCopy: () async {
            final text =
                '${getVerse(surah, verse)} (${getSurahNameArabic(surah)}: $verse)';
            await Clipboard.setData(ClipboardData(text: text));

            ShowMessage.success(S.of(context).copyAyah);
          },
          onBookmark: () async {
            final l10n = S.of(context);
            final result = await AyahNoteDialog.show(
              context,
              surah: surah,
              verse: verse,
              existingNote: existingNote,
            );
            if (!mounted) return;
            if (result is AyahNoteSaved) {
              if (existingNote != null) {
                await cubit.updateNote(result.note);
                ShowMessage.success(l10n.noteUpdatedMessage);
              } else {
                await cubit.addNote(result.note);
                ShowMessage.success(l10n.noteSavedMessage);
              }
            } else if (result is AyahNoteDeleted) {
              await cubit.deleteNote(result.id);
              ShowMessage.success(l10n.noteDeletedMessage);
            }
          },
        );
      } finally {
        cubit.removeHighlightVerse(highlight);
      }
    }

    return HoverBackButton(
      onBack: () {
        Navigator.of(context).maybePop();
      },
      child: GestureDetector(
        onTap: () {
          setState(() {
            isShowBottomBar = !isShowBottomBar;
          });
        },
        child: Stack(
          children: [
            ValueListenableBuilder<Box<TasmeeErrorModel>>(
              valueListenable: HiveHelper.errorsBox.listenable(),
              builder: (context, box, _) {
                return QuranPageView(
                  pageController: controller,
                  isDarkMode: Theme.of(context).brightness == Brightness.dark,
                  isTajweed: widget.isTajweedMode,
                  pageHeaderBuilder: (context, pageIndex) {
                    return QuranTopBarWidget(
                      pageController: controller,
                      pageNumber: pageIndex,
                    );
                  },
                  onPageChanged: (page) {
                    context.read<QuranCubit>().saveQuranLastPage(page - 1);
                  },
                  onLongPress: handleLongPress,
                  onWordTap: (surah, verse, wordIndex, word) {
                    final mistake = _tasmee.getEvaluatedWordError(
                      surah,
                      verse,
                      wordIndex,
                    );
                    if (mistake != null) {
                      TasmeeWordErrorDialog.showFromMistake(
                        context,
                        mistake: mistake,
                      );
                      return;
                    }
                    final savedId = TasmeeWordErrorDialog.errorId(
                      surah,
                      verse,
                      wordIndex,
                    );
                    final saved = box.get(savedId);
                    if (saved != null) {
                      TasmeeWordErrorDialog.showFromSaved(context, saved: saved);
                      return;
                    }
                    setState(() {
                      isShowBottomBar = !isShowBottomBar;
                    });
                  },
                  highlights: highlights,
                  wordHighlights: [
                    ...box.values.map(
                      (e) => WordHighlight(
                        surah: e.surah,
                        verseNumber: e.verse,
                        wordIndex: e.wordIndex,
                        backgroundColor: Color(e.color).withValues(alpha: 0.35),
                      ),
                    ),
                    ..._tasmee.buildWordHighlightsForPage(currentPageNumber),
                  ],
                );
              },
            ),
            if (_tasmee.isActive)
              const Positioned(
                bottom: 8,
                left: 10,
                right: 10,
                child: TasmeeActiveBar(),
              )
            else if (isShowBottomBar)
              Positioned(
                bottom: 8,
                left: 10,
                right: 10,
                child: QuranGlassesBottomBar(
                  currentPageNumber: currentPageNumber,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
