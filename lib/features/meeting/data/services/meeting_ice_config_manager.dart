import 'dart:async';

import 'package:dio/dio.dart';
import 'package:p2p_rooms/p2p_rooms.dart';

/// Multi-tier dynamic relay & ICE (STUN/TURN) manager modeled after
/// `quran_meeting`.
class MeetingIceConfigManager {
  static const List<String> defaultRelays = [
    'wss://quran-maglis.recitequrankarem.workers.dev',
    'wss://relay.damus.io',
    'wss://relay.primal.net',
    'wss://relay.snort.social',
  ];

  static const List<String> _deadDomains = [
    'nostr.mom',
    'nos.lol',
    'offchain.pub',
    'nostr.bitcoiner.social',
    'relay.nostr.band',
    'relay.0xchat.com',
  ];

  static const List<Map<String, dynamic>> defaultIceServerMaps = [
    {'urls': 'stun:stun.l.google.com:19302'},
    {'urls': 'stun:stun1.l.google.com:19302'},
    {'urls': 'stun:stun.cloudflare.com:3478'},
    {'urls': 'stun:stun.relay.metered.ca:80'},
    {'urls': 'stun:free.expressturn.com:3478'},
    {
      'urls': 'turn:global.relay.metered.ca:80',
      'username': '44f9116bb80fac8c92b6bd6c',
      'credential': 'YunizT++uS0H1GRg',
    },
    {
      'urls': 'turn:global.relay.metered.ca:80?transport=tcp',
      'username': '44f9116bb80fac8c92b6bd6c',
      'credential': 'YunizT++uS0H1GRg',
    },
    {
      'urls': 'turn:global.relay.metered.ca:443',
      'username': '44f9116bb80fac8c92b6bd6c',
      'credential': 'YunizT++uS0H1GRg',
    },
    {
      'urls': 'turns:global.relay.metered.ca:443?transport=tcp',
      'username': '44f9116bb80fac8c92b6bd6c',
      'credential': 'YunizT++uS0H1GRg',
    },
    {
      'urls': 'turn:free.expressturn.com:3478',
      'username': '000000002109057653',
      'credential': 'mtGI2hInpxcwhvd4+cP1mdqXcSo=',
    },
    {
      'urls': 'turn:free.expressturn.com:3478?transport=tcp',
      'username': '000000002109057653',
      'credential': 'mtGI2hInpxcwhvd4+cP1mdqXcSo=',
    },
  ];

  static const _configEndpoints = [
    'https://quran-maglis.recitequrankarem.workers.dev/config',
    'https://cdn.jsdelivr.net/gh/Recite-Quran/Natlu@Natlu-%D8%A7%D9%84%D8%AD%D9%85%D8%AF%D9%84%D9%84%D9%87/maglis_relay/maglis_config.json',
    'https://raw.githubusercontent.com/Recite-Quran/Natlu/Natlu-%D8%A7%D9%84%D8%AD%D9%85%D8%AF%D9%84%D9%84%D9%87/maglis_relay/maglis_config.json',
  ];

  static const int _syncTtlMs = 15 * 60 * 1000;
  static int _lastSuccessfulSyncMs = 0;
  static Future<void>? _syncFuture;

  static List<String> _relays = List<String>.from(defaultRelays);
  static List<IceServer> _iceServers = _parseServerList(defaultIceServerMaps);

  static List<Uri> get relays => _relays.map(Uri.parse).toList(growable: false);
  static List<IceServer> get iceServers =>
      List<IceServer>.unmodifiable(_iceServers);

  static Future<void> syncRemoteConfig() {
    final now = DateTime.now().millisecondsSinceEpoch;
    if (_lastSuccessfulSyncMs > 0 &&
        (now - _lastSuccessfulSyncMs) < _syncTtlMs) {
      return Future<void>.value();
    }
    if (_syncFuture != null) return _syncFuture!;
    _syncFuture = _performSync().whenComplete(() {
      _syncFuture = null;
    });
    return _syncFuture!;
  }

  static Future<void> _performSync() async {
    final dio = Dio(
      BaseOptions(
        connectTimeout: const Duration(seconds: 5),
        receiveTimeout: const Duration(seconds: 5),
      ),
    );
    for (final url in _configEndpoints) {
      try {
        final response = await dio.get<dynamic>(url);
        final data = response.data;
        if (data is! Map<String, dynamic>) continue;

        final rawRelays = data['relays'];
        if (rawRelays is List) {
          final parsedRelays = rawRelays
              .whereType<String>()
              .map((r) => r.trim())
              .where(
                (r) =>
                    r.startsWith('wss://') &&
                    !_deadDomains.any((d) => r.contains(d)),
              )
              .toList();
          if (parsedRelays.isNotEmpty) {
            _relays = parsedRelays;
          }
        }

        final rawRtc = data['rtc'];
        if (rawRtc is List) {
          final parsedServers = _parseServerList(
            rawRtc.whereType<Map>().map((m) => Map<String, dynamic>.from(m)).toList(),
          );
          if (parsedServers.isNotEmpty) {
            _iceServers = parsedServers;
          }
        }

        _lastSuccessfulSyncMs = DateTime.now().millisecondsSinceEpoch;
        return;
      } catch (_) {}
    }
  }

  static List<IceServer> _parseServerList(List<Map<String, dynamic>> raw) {
    final out = <IceServer>[];
    for (final m in raw) {
      final urls = m['urls'];
      final urlList = switch (urls) {
        String s => [s],
        List l => l.whereType<String>().toList(),
        _ => const <String>[],
      };
      if (urlList.isEmpty) continue;
      final username = m['username']?.toString();
      final credential = m['credential']?.toString();
      for (final u in urlList) {
        if (username != null &&
            username.isNotEmpty &&
            credential != null &&
            credential.isNotEmpty) {
          out.add(IceServer(urls: [u], username: username, credential: credential));
        } else {
          out.add(IceServer(urls: [u]));
        }
      }
    }
    return out;
  }
}

