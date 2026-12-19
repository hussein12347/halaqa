// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'saved_html_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class SavedHtmlModelAdapter extends TypeAdapter<SavedHtmlModel> {
  @override
  final int typeId = 5;

  @override
  SavedHtmlModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return SavedHtmlModel(
      id: fields[0] as String,
      fileName: fields[1] as String,
      filePath: fields[2] as String,
      fileSize: fields[3] as int,
      savedAt: fields[4] as DateTime,
    );
  }

  @override
  void write(BinaryWriter writer, SavedHtmlModel obj) {
    writer
      ..writeByte(5)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.fileName)
      ..writeByte(2)
      ..write(obj.filePath)
      ..writeByte(3)
      ..write(obj.fileSize)
      ..writeByte(4)
      ..write(obj.savedAt);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SavedHtmlModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
