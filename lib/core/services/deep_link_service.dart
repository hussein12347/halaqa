import 'dart:async';
import 'dart:io' show Platform, Process;

import 'package:app_links/app_links.dart';
import 'package:flutter/foundation.dart';
import 'package:halaqa/features/meeting/data/models/meeting_models.dart';

/// Registers the `halaqa://` custom URL scheme (on Windows) and listens for
/// incoming meeting deep links (`halaqa://m/...` or GitHub Pages `?m=...`).
class DeepLinkService {
  DeepLinkService._();

  static final AppLinks _appLinks = AppLinks();
  static StreamSubscription<Uri>? _subscription;

  static Future<void> init({
    required ValueChanged<MeetingSessionInfo> onMeetingLink,
  }) async {
    if (kIsWeb) return;
    await _registerWindowsSchemeIfNeeded();

    try {
      final initialUri = await _appLinks.getInitialLink();
      if (initialUri != null) {
        final meeting = MeetingSessionInfo.tryParseInput(initialUri.toString());
        if (meeting != null) {
          onMeetingLink(meeting);
        }
      }
    } catch (e) {
      debugPrint('DeepLink getInitialLink error: $e');
    }

    await _subscription?.cancel();
    _subscription = _appLinks.uriLinkStream.listen(
      (uri) {
        final meeting = MeetingSessionInfo.tryParseInput(uri.toString());
        if (meeting != null) {
          onMeetingLink(meeting);
        }
      },
      onError: (Object err) {
        debugPrint('DeepLink stream error: $err');
      },
    );
  }

  static Future<void> _registerWindowsSchemeIfNeeded() async {
    if (!Platform.isWindows) return;
    try {
      final exePath = Platform.resolvedExecutable;
      const baseKey = r'HKCU\Software\Classes\halaqa';
      await Process.run('reg', [
        'add',
        baseKey,
        '/ve',
        '/d',
        'URL:Halaqa Protocol',
        '/f',
      ]);
      await Process.run('reg', [
        'add',
        baseKey,
        '/v',
        'URL Protocol',
        '/d',
        '',
        '/f',
      ]);
      await Process.run('reg', [
        'add',
        '$baseKey\\shell\\open\\command',
        '/ve',
        '/d',
        '"$exePath" "%1"',
        '/f',
      ]);
    } catch (e) {
      debugPrint('Failed to register Windows URL scheme: $e');
    }
  }

  static Future<void> dispose() async {
    await _subscription?.cancel();
    _subscription = null;
  }
}

