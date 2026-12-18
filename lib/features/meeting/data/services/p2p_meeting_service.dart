import 'dart:convert';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:halaqa/features/meeting/data/models/meeting_models.dart';
import 'package:halaqa/features/meeting/data/services/meeting_ice_config_manager.dart';
import 'package:p2p_rooms/meeting_ui.dart';
import 'package:p2p_rooms/p2p_rooms.dart';

/// Connects `MeetingRoomController` over P2P WebRTC + Nostr signaling.
class P2PMeetingService {
  static Uint8List deriveNostrSecret(MeetingSessionInfo meeting) {
    final digest = sha256.convert(
      utf8.encode(
        'halaqa_meeting|nostr|${meeting.id}|${meeting.password}',
      ),
    );
    return Uint8List.fromList(digest.bytes);
  }

  static IceConfig buildIceConfig() {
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

    await p2p.initialize(
      config: P2PConfig(
        signaling: adapter,
        ice: buildIceConfig(),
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
                password: meeting.password,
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
              password: meeting.password,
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
