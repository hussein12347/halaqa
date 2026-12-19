import 'package:halaqa/core/constants.dart';
import 'package:hive/hive.dart';

part 'saved_html_model.g.dart';

@HiveType(typeId: kSavedHtmlHiveId)
class SavedHtmlModel extends HiveObject {
  SavedHtmlModel({
    required this.id,
    required this.fileName,
    required this.filePath,
    required this.fileSize,
    required this.savedAt,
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
}

