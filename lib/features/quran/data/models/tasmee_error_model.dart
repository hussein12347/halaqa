import 'package:halaqa/core/constants.dart';
import 'package:hive_flutter/adapters.dart';

part 'tasmee_error_model.g.dart';

@HiveType(typeId: kErrorsHiveId)
class TasmeeErrorModel extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final int surah;

  @HiveField(2)
  final int verse;

  @HiveField(3)
  final int wordIndex;

  @HiveField(4)
  final String wordText;

  @HiveField(5)
  final String errorLabel;

  @HiveField(6)
  final int color;

  @HiveField(7)
  final String? spokenText;

  @HiveField(8)
  final String? expectedText;

  @HiveField(9)
  final String? detailsText;

  TasmeeErrorModel({
    required this.id,
    required this.surah,
    required this.verse,
    required this.wordIndex,
    required this.wordText,
    required this.errorLabel,
    required this.color,
    this.spokenText,
    this.expectedText,
    this.detailsText,
  });

  factory TasmeeErrorModel.fromJson(Map<String, dynamic> json) {
    return TasmeeErrorModel(
      id: json['id'] as String,
      surah: json['surah'] as int,
      verse: json['verse'] as int,
      wordIndex: json['wordIndex'] as int,
      wordText: json['wordText'] as String,
      errorLabel: json['errorLabel'] as String,
      color: json['color'] as int,
      spokenText: json['spokenText'] as String?,
      expectedText: json['expectedText'] as String?,
      detailsText: json['detailsText'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'surah': surah,
      'verse': verse,
      'wordIndex': wordIndex,
      'wordText': wordText,
      'errorLabel': errorLabel,
      'color': color,
      'spokenText': spokenText,
      'expectedText': expectedText,
      'detailsText': detailsText,
    };
  }
}

