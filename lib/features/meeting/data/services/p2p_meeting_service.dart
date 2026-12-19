import 'dart:convert';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:halaqa/features/meeting/data/models/meeting_models.dart';
import 'package:halaqa/features/meeting/data/services/meeting_ice_config_manager.dart';
import 'package:p2p_rooms/meeting_ui.dart';
import 'package:p2p_rooms/p2p_rooms.dart';

/// Connects `MeetingRoomController` over P2P WebRTC + Nostr signaling
/// using the exact same relay and STUN/TURN servers as `quran_meeting`.
class P2PMeetingService {
  static const String _envTurnUser = String.fromEnvironment('TURN_USER');
  static const String _envTurnPass = String.fromEnvironment('TURN_PASS');
  static const String _envTurnUrl = String.fromEnvironment('TURN_URL');
  static const String _envTurnProvider = String.fromEnvironment(
    'TURN_PROVIDER',
    defaultValue: 'metered',
  );
  static const String _iceCredentialsUrl = '';

  static Uint8List deriveNostrSecret(MeetingSessionInfo meeting) {
    final digest = sha256.convert(
      utf8.encode(
        'halaqa_meeting|nostr|${meeting.id}|${meeting.effectivePassword}',
      ),
    );
    return Uint8List.fromList(digest.bytes);
  }

  static IceConfig buildIceConfig() {
    final user = _envTurnUser.trim();
    final pass = _envTurnPass.trim();
    final customUrl = _envTurnUrl.trim();

    if (user.isNotEmpty && pass.isNotEmpty) {
      var ice = IceConfig(
        servers: [...PublicStun.all, PublicStun.googleExtra],
        relayFallbackAfter: 2,
      );
      final turnServers = switch (_envTurnProvider.toLowerCase()) {
        'expressturn' => TurnServers.expressTurn(
          username: user,
          credential: pass,
          host: 'free.expressturn.com',
        ),
        'custom' when customUrl.isNotEmpty => TurnServers.custom(
          urls: [customUrl],
          username: user,
          credential: pass,
        ),
        _ => TurnServers.metered(username: user, credential: pass),
      };
      ice = ice.withServers(turnServers);
      return ice;
    }

    return IceConfig(
      servers: MeetingIceConfigManager.iceServers,
      relayFallbackAfter: 2,
    );
  }

  MeetingConnector connectorFor(MeetingSessionInfo meeting) =>
      (request) => connect(meeting, request);

  Future<MeetingConnection> connect(
    MeetingSessionInfo meeting,
    MeetingJoinRequest request,
  ) async {
    await MeetingIceConfigManager.syncRemoteConfig();

    final p2p = P2PRooms();
    final adapter = NostrSignalingAdapter(
      relays: MeetingIceConfigManager.relays,
      initialSecret: deriveNostrSecret(meeting),
    );

    final iceProviders = <IceServerProvider>[
      if (_iceCredentialsUrl.trim().isNotEmpty)
        HttpIceServerProvider(Uri.parse(_iceCredentialsUrl.trim())),
    ];

    await p2p.initialize(
      config: P2PConfig(
        signaling: adapter,
        ice: buildIceConfig(),
        iceProviders: iceProviders,
        media: const MediaConfig(
          video: VideoConfig(
            width: 640,
            height: 480,
            frameRate: 20,
            maxBitrateKbps: 450,
          ),
        ),
        retry: const RetryPolicy(
          maxAttempts: 12,
          initialDelay: Duration(milliseconds: 500),
          maxDelay: Duration(seconds: 4),
          iceRestartAttempts: 4,
        ),
        connectTimeout: const Duration(seconds: 10),
        joinTimeout: request.joinTimeout,
        hostMigration: false,
        logger: request.logger,
      ),
    );

    try {
      final room = meeting.isHost
          ? await p2p.createRoom(
              options: RoomOptions(
                roomId: meeting.id,
                password: meeting.effectivePassword,
                maxParticipants: 12,
                audioEnabled: request.audioEnabled,
                videoEnabled: request.videoEnabled,
                displayName: request.displayName,
                metadata: request.metadata,
                requireApproval: false,
                screenShare: const ScreenShareSettings(
                  policy: ScreenSharePolicy.anyone,
                  maxConcurrent: 4,
                ),
              ),
            )
          : await p2p.joinRoom(
              roomId: meeting.id,
              password: meeting.effectivePassword,
              options: JoinOptions(
                displayName: request.displayName,
                audioEnabled: request.audioEnabled,
                videoEnabled: request.videoEnabled,
                metadata: request.metadata,
              ),
            );
      return MeetingConnection(p2p: p2p, room: room);
    } catch (_) {
      await p2p.dispose();
      rethrow;
    }
  }
}
