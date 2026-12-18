import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:halaqa/features/meeting/data/models/meeting_models.dart';
import 'package:halaqa/features/meeting/presentation/views/meeting_view.dart';
import 'package:halaqa/features/quran/data/models/reciter_model.dart';
import 'package:halaqa/features/quran/data/repos/quran_repo_impl.dart';
import 'package:halaqa/features/quran/presentation/manger/quran/quran_cubit.dart';
import 'package:halaqa/features/quran/presentation/views/notes_view.dart';
import 'package:halaqa/features/quran/presentation/views/quran_search_view.dart';
import 'package:halaqa/features/quran/presentation/views/widgets/quran_page_view/ayah_tadabour_sheet.dart';
import 'package:halaqa/features/quran/presentation/views/widgets/quran_page_view/quran_page_view.dart';
import 'package:halaqa/features/settings/presentation/views/reciter_surahs_download_screen.dart';
import 'package:halaqa/features/settings/presentation/views/reciters_download_screen.dart';

import '../features/NavBar/presentation/views/nav_bar.dart';

/// Arguments passed to [AppRouter.kQuranPageRoute].
class QuranPageRouteArgs {
  final int initialPageIndex;
  final int? highlightSurah;
  final int? highlightAyah;

  const QuranPageRouteArgs({
    required this.initialPageIndex,
    this.highlightSurah,
    this.highlightAyah,
  });
}

/// Arguments passed to [AppRouter.kTadabourRoute].
class TadabourRouteArgs {
  final int pageNumber;
  final int surahNumber;
  final int ayaNumber;

  const TadabourRouteArgs({
    required this.pageNumber,
    required this.surahNumber,
    required this.ayaNumber,
  });
}

class AppRouter {
  AppRouter._();

  static const String kNavBarRoute = '/';
  static const String kQuranPageRoute = '/quran-page';
  static const String kTadabourRoute = '/tadabour';
  static const String kRecitersDownloadRoute = '/reciters-download';
  static const String kReciterSurahsDownloadRoute = '/reciter-surahs-download';
  static const String kNotesRoute = '/notes';
  static const String kQuranSearchRoute = '/quran-search';
  static const String kMeetingRoute = '/meeting';

  static final GoRouter router = GoRouter(
    initialLocation: kNavBarRoute,
    routes: [
      GoRoute(
        path: kNavBarRoute,
        name: kNavBarRoute,
        builder: (context, state) => const NavBar(),
      ),
      GoRoute(
        path: kMeetingRoute,
        name: kMeetingRoute,
        builder: (context, state) {
          final session = state.extra is MeetingSessionInfo
              ? state.extra as MeetingSessionInfo
              : MeetingSessionInfo.createNew();
          return MeetingView(meeting: session);
        },
      ),
      GoRoute(
        path: '/m/:code',
        builder: (context, state) {
          final code = state.pathParameters['code'] ?? '';
          final session =
              MeetingSessionInfo.tryParseInput(code) ??
              MeetingSessionInfo.createNew();
          return MeetingView(meeting: session);
        },
      ),
      GoRoute(
        path: kQuranPageRoute,
        name: kQuranPageRoute,
        builder: (context, state) {
          final extra = state.extra;
          final int initialPageIndex;
          int? highlightSurah;
          int? highlightAyah;
          if (extra is QuranPageRouteArgs) {
            initialPageIndex = extra.initialPageIndex;
            highlightSurah = extra.highlightSurah;
            highlightAyah = extra.highlightAyah;
          } else {
            initialPageIndex = (extra as int?) ?? 0;
          }
          return BlocProvider(
            create: (_) => QuranCubit(
              quranRepo: QuranRepoImpl(),
            )..initQuran(initialPage: initialPageIndex),
            child: Scaffold(
              body: QuranPageViewWidget(
                initialHighlightSurah: highlightSurah,
                initialHighlightAyah: highlightAyah,
              ),
            ),
          );
        },
      ),
      GoRoute(
        path: kTadabourRoute,
        name: kTadabourRoute,
        builder: (context, state) {
          final args = state.extra as TadabourRouteArgs;
          return TadabourView(
            pageNumber: args.pageNumber,
            surahNumber: args.surahNumber,
            ayaNumber: args.ayaNumber,
          );
        },
      ),
      GoRoute(
        path: kRecitersDownloadRoute,
        name: kRecitersDownloadRoute,
        builder: (context, state) => const RecitersDownloadScreen(),
      ),
      GoRoute(
        path: kReciterSurahsDownloadRoute,
        name: kReciterSurahsDownloadRoute,
        builder: (context, state) {
          final reciter = state.extra as ReciterModel;
          return ReciterSurahsDownloadScreen(reciter: reciter);
        },
      ),
      GoRoute(
        path: kNotesRoute,
        name: kNotesRoute,
        builder: (context, state) => const NotesView(),
      ),
      GoRoute(
        path: kQuranSearchRoute,
        name: kQuranSearchRoute,
        builder: (context, state) => const QuranSearchView(),
      ),
    ],
  );
}
