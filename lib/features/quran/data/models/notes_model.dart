import 'package:halaqa/core/constants.dart';
import 'package:hive_flutter/adapters.dart';

part 'notes_model.g.dart';

@HiveType(typeId: kNotesHiveId)
class NotesModel extends HiveObject {
  @HiveField(0)
  final int surah;

  @HiveField(1)
  final int verse;

  @HiveField(2)
  final String note;

  @HiveField(3)
  final String id;

  @HiveField(4)
  final int color;

  NotesModel({
    required this.id,
    required this.surah,
    required this.verse,
    required this.note,
    required this.color,
  });

  factory NotesModel.fromJson(Map<String, dynamic> json) {
    return NotesModel(
      id: json['id'] as String,
      surah: json['surah'] as int,
      verse: json['verse'] as int,
      note: json['note'] as String,
      color: json['color'] as int,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'surah': surah,
      'verse': verse,
      'note': note,
      'color': color,
    };
  }
}
