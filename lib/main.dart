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
    try {
      await JustAudioBackground.init(
        androidNotificationChannelId: 'com.example.halaqa.channel.audio',
        androidNotificationChannelName: 'Halaqa Audio Playback',
        androidNotificationOngoing: true,
      );
    } catch (_) {}
  }
  final themeController = await ThemeController.create();

  runApp(HalaqaApp(themeController: themeController));

  try {
    await DeepLinkService.init(
      onMeetingLink: (session) async {
        final existing = HiveHelper.meetingHistoryBox.get(session.id);
        final resolved = session.withExistingHistory(existing);
        await HiveHelper.addMeetingHistory(
          MeetingHistoryModel(
            id: resolved.id,
            title: resolved.title,
            password: resolved.password,
            isHost: resolved.isHost,
            joinedAt: DateTime.now(),
          ),
        );
        AppRouter.router.push(AppRouter.kMeetingRoute, extra: resolved);
      },
    );
  } catch (_) {}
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

            // Responsive font scaling so text stays crisp on small screens.
            builder: (context, child) {
              if (child == null) return const SizedBox.shrink();
              final mq = MediaQuery.of(context);
              final width = mq.size.width;
              final responsiveFactor =
                  width < 600 ? (width / 420).clamp(0.84, 0.93) : 1.0;
              final baseScale = mq.textScaler.scale(1.0).clamp(0.88, 1.12);
              return MediaQuery(
                data: mq.copyWith(
                  textScaler: TextScaler.linear(baseScale * responsiveFactor),
                ),
                child: child,
              );
            },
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
