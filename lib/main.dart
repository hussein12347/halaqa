import 'dart:io' show Platform;
import 'dart:ui' show PointerDeviceKind;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:just_audio_background/just_audio_background.dart';
import 'package:just_audio_media_kit/just_audio_media_kit.dart';
import 'package:qcf_quran_plus/qcf_quran_plus.dart';
import 'package:halaqa/core/helpers/hive_helper.dart';
import 'package:halaqa/core/services/deep_link_service.dart';
import 'package:halaqa/features/meeting/data/models/meeting_models.dart';
import 'package:halaqa/router/app_router.dart';
import 'package:toastification/toastification.dart';

import 'core/theme/theme.dart';
import 'generated/l10n.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await HiveHelper.init();
  await QcfQuranPlus.init();
  PageInkStore.instance.allowNetwork = false;
  if (!kIsWeb && (Platform.isWindows || Platform.isLinux)) {
    JustAudioMediaKit.ensureInitialized();
  } else if (!kIsWeb &&
      (Platform.isAndroid || Platform.isIOS || Platform.isMacOS)) {
    await JustAudioBackground.init(
      androidNotificationChannelId: 'com.example.halaqa.channel.audio',
      androidNotificationChannelName: 'Halaqa Audio Playback',
      androidNotificationOngoing: true,
    );
  }
  final themeController = await ThemeController.create();

  runApp(HalaqaApp(themeController: themeController));

  await DeepLinkService.init(
    onMeetingLink: (session) async {
      await HiveHelper.addMeetingHistory(
        MeetingHistoryModel(
          id: session.id,
          title: session.title,
          password: session.password,
          isHost: session.isHost,
          joinedAt: DateTime.now(),
        ),
      );
      AppRouter.router.push(AppRouter.kMeetingRoute, extra: session);
    },
  );
}

class HalaqaApp extends StatelessWidget {
  const HalaqaApp({super.key, required this.themeController});

  final ThemeController themeController;

  @override
  Widget build(BuildContext context) {
    return ThemeBuilder(
      controller: themeController,
      builder: (context, theme) {
        return ToastificationWrapper(
          child: MaterialApp.router(
            title: 'Halaqa',
            debugShowCheckedModeBanner: false,
            scrollBehavior: const _AppScrollBehavior(),

            // Theme
            theme: theme.lightTheme,
            darkTheme: theme.darkTheme,
            themeMode: theme.themeMode,

            // Localization
            locale: theme.locale,
            localizationsDelegates: const [
              S.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            supportedLocales: S.delegate.supportedLocales,

            // Navigation
            routerConfig: AppRouter.router,
          ),
        );
      },
    );
  }
}

class _AppScrollBehavior extends MaterialScrollBehavior {
  const _AppScrollBehavior();

  @override
  Set<PointerDeviceKind> get dragDevices => PointerDeviceKind.values.toSet();
}
