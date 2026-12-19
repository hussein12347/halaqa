import 'dart:convert';

import 'package:halaqa/core/constants.dart';
import 'package:halaqa/features/meeting/data/models/mushaf_stroke.dart';
import 'package:hive/hive.dart';

part 'saved_pdf_model.g.dart';

@HiveType(typeId: kSavedPdfHiveId)
class SavedPdfModel extends HiveObject {
  SavedPdfModel({
    required this.id,
    required this.fileName,
    required this.filePath,
    required this.fileSize,
    required this.savedAt,
    this.saveAnnotations = false,
    this.strokesJson = '[]',
  });

  @HiveField(0)
  final String id;

  @HiveField(1)
  final String fileName;

  @HiveField(2)
  final String filePath;

  @HiveField(3)
  final int fileSize;

  @HiveField(4)
  final DateTime savedAt;

  @HiveField(5)
  final bool saveAnnotations;

  @HiveField(6)
  final String strokesJson;

  List<MushafStroke> decodeStrokes() {
    try {
      final list = jsonDecode(strokesJson) as List<dynamic>;
      return list
          .whereType<Map<String, dynamic>>()
          .map(MushafStroke.fromJson)
          .toList();
    } catch (_) {
      return <MushafStroke>[];
    }
  }

  static String encodeStrokes(List<MushafStroke> strokes) {
    return jsonEncode(strokes.map((s) => s.toJson()).toList());
  }

  SavedPdfModel copyWith({
    String? id,
    String? fileName,
    String? filePath,
    int? fileSize,
    DateTime? savedAt,
    bool? saveAnnotations,
    String? strokesJson,
  }) {
    return SavedPdfModel(
      id: id ?? this.id,
      fileName: fileName ?? this.fileName,
      filePath: filePath ?? this.filePath,
      fileSize: fileSize ?? this.fileSize,
      savedAt: savedAt ?? this.savedAt,
      saveAnnotations: saveAnnotations ?? this.saveAnnotations,
      strokesJson: strokesJson ?? this.strokesJson,
    );
  }
}

