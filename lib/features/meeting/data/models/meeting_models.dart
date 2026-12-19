import 'dart:math';

import 'package:halaqa/core/constants.dart';
import 'package:hive_flutter/adapters.dart';

part 'meeting_models.g.dart';

/// Recurrence modes supported in the Home Meeting Schedule.
enum MeetingRecurrenceType { weekly, monthly, yearlyDates }

/// Lightweight runtime descriptor for launching or joining a meeting.
class MeetingSessionInfo {
  final String id;
  final String title;
  final String password;
  final bool isHost;

  const MeetingSessionInfo({
    required this.id,
    required this.title,
    required this.password,
    this.isHost = true,
  });

  /// Short human-friendly code encoding room ID + password (e.g. `HLQ-7F3A-9B2C`).
  String get shortCode => '$id-$password';

  /// P2P rooms requires passwords with at least 6 characters.
  String get effectivePassword =>
      password.length >= 6 ? password : 'hlq_${password}_pw';

  /// Compact shareable GitHub Pages link that opens the meeting directly.
  String get shortLink => 'https://hussein12347.github.io/halaqa/?m=$shortCode';

  static String generateShortId() {
    const chars = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
    final rand = Random.secure();
    final part = List.generate(4, (_) => chars[rand.nextInt(chars.length)]).join();
    return 'HLQ-$part';
  }

  static String generateShortPassword() {
    const chars = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
    final rand = Random.secure();
    return List.generate(4, (_) => chars[rand.nextInt(chars.length)]).join();
  }

  factory MeetingSessionInfo.createNew({String? title}) {
    final cleanTitle = title?.trim();
    return MeetingSessionInfo(
      id: generateShortId(),
      title: (cleanTitle != null && cleanTitle.isNotEmpty)
          ? cleanTitle
          : 'Halaqa Meeting',
      password: generateShortPassword(),
      isHost: true,
    );
  }

  /// Parses a short link (`https://hussein12347.github.io/halaqa/?m=HLQ-XXXX-YYYY`,
  /// `halaqa://m/...`) or raw short code (`HLQ-XXXX-YYYY`).
  static MeetingSessionInfo? tryParseInput(
    String raw, {
    String fallbackTitle = 'Halaqa Meeting',
  }) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return null;

    String token = trimmed;
    final uri = Uri.tryParse(trimmed);
    if (uri != null && uri.hasScheme) {
      final mParam = uri.queryParameters['m']?.trim();
      if (mParam != null && mParam.isNotEmpty) {
        token = mParam;
      } else if (uri.pathSegments.isNotEmpty) {
        token = uri.pathSegments.last.trim();
      }
    } else if (trimmed.contains('?m=')) {
      token = trimmed.split('?m=').last.split('&').first.trim();
    } else if (trimmed.contains('/m/')) {
      token = trimmed.split('/m/').last.split('?').first.trim();
    }

    token = token.toUpperCase().replaceAll(RegExp(r'[^A-Z0-9\-]'), '');
    if (token.isEmpty) return null;

    final parts = token.split('-').where((p) => p.isNotEmpty).toList();
    if (parts.length >= 3 && parts.first == 'HLQ') {
      final id = '${parts[0]}-${parts[1]}';
      final pw = parts[2];
      return MeetingSessionInfo(
        id: id,
        title: fallbackTitle,
        password: pw,
        isHost: false,
      );
    }

    return MeetingSessionInfo(
      id: token,
      title: fallbackTitle,
      password: 'hlq_${token}_pw',
      isHost: false,
    );
  }

  /// Preserves the original host role and title when reopening a meeting that
  /// already exists in local history (e.g. clicking a shared link as the host).
  MeetingSessionInfo withExistingHistory(MeetingHistoryModel? existing) {
    if (existing == null) return this;
    return MeetingSessionInfo(
      id: id,
      title: existing.title.trim().isNotEmpty ? existing.title : title,
      password: password.isNotEmpty ? password : existing.password,
      isHost: isHost || existing.isHost,
    );
  }
}

@HiveType(typeId: kMeetingHistoryHiveId)
class MeetingHistoryModel extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String title;

  @HiveField(2)
  final String password;

  @HiveField(3)
  final bool isHost;

  @HiveField(4)
  final DateTime joinedAt;

  MeetingHistoryModel({
    required this.id,
    required this.title,
    required this.password,
    required this.isHost,
    required this.joinedAt,
  });

  MeetingSessionInfo toSessionInfo() => MeetingSessionInfo(
        id: id,
        title: title,
        password: password,
        isHost: isHost,
      );
}

@HiveType(typeId: kMeetingScheduleHiveId)
class MeetingScheduleModel extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String title;

  @HiveField(2)
  final String password;

  @HiveField(3)
  final int hour;

  @HiveField(4)
  final int minute;

  /// 0 = weekly, 1 = monthly, 2 = yearlyDates
  @HiveField(5)
  final int recurrenceIndex;

  /// Weekday numbers (DateTime.monday=1 .. DateTime.sunday=7)
  @HiveField(6)
  final List<int> weekdays;

  /// Month days (1..31)
  @HiveField(7)
  final List<int> monthDays;

  /// Specific dates formatted as `YYYY-MM-DD`
  @HiveField(8)
  final List<String> yearlyDates;

  MeetingScheduleModel({
    required this.id,
    required this.title,
    required this.password,
    required this.hour,
    required this.minute,
    required this.recurrenceIndex,
    this.weekdays = const [],
    this.monthDays = const [],
    this.yearlyDates = const [],
  });

  MeetingRecurrenceType get recurrenceType => MeetingRecurrenceType
      .values[recurrenceIndex.clamp(0, MeetingRecurrenceType.values.length - 1)];

  MeetingSessionInfo toSessionInfo() => MeetingSessionInfo(
        id: id,
        title: title,
        password: password,
        isHost: true,
      );
}

