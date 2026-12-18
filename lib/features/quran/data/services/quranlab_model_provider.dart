import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:quran_tarteel/quran_tarteel.dart';

/// Shared singleton holding the single [TajweedClient], [TajweedModel],
/// and bundled [QuranRepository] per process.
class QuranLabModelProvider {
  QuranLabModelProvider._();

  static final QuranLabModelProvider instance = QuranLabModelProvider._();

  static const String _mobileApiKey = String.fromEnvironment('QURANLAB_KEY');
  static const String _desktopApiKey =
      String.fromEnvironment('QURANLAB_DESKTOP_KEY');

  TajweedClient? _client;
  TajweedModel? _model;
  QuranRepository? _repo;

  bool get isReady => _model != null && (_repo?.isLoaded ?? false);
  TajweedModel? get model => _model;
  QuranRepository? get repository => _repo;

  static bool get isDesktop =>
      !kIsWeb && (Platform.isWindows || Platform.isLinux || Platform.isMacOS);

  Future<String> _resolveApiKey() async {
    String key = isDesktop
        ? (_desktopApiKey.isNotEmpty ? _desktopApiKey : _mobileApiKey)
        : _mobileApiKey;

    if (key.isEmpty && kDebugMode && !kIsWeb) {
      try {
        final file = File('quranlab.json');
        if (await file.exists()) {
          final map =
              jsonDecode(await file.readAsString()) as Map<String, dynamic>;
          final desktop = map['QURANLAB_DESKTOP_KEY']?.toString() ?? '';
          final mobile = map['QURANLAB_KEY']?.toString() ?? '';
          key = isDesktop ? (desktop.isNotEmpty ? desktop : mobile) : mobile;
        }
      } catch (_) {}
    }
    return key;
  }

  Future<void> ensureInitialized({
    void Function(int done, int total)? onModelProgress,
  }) async {
    if (_client == null) {
      final apiKey = await _resolveApiKey();
      if (apiKey.isEmpty) {
        throw StateError('QURANLAB_KEY / QURANLAB_DESKTOP_KEY is missing');
      }
      _client = await TajweedClient.create(
        apiKey,
        options: const TajweedClientOptions(appId: 'com.example.halaqa'),
      );
    }

    _model ??= await _client!.model(onProgress: onModelProgress);
    _repo ??= await QuranRepository.loadBundled();
  }
}

