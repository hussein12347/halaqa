// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'saved_pdf_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class SavedPdfModelAdapter extends TypeAdapter<SavedPdfModel> {
  @override
  final int typeId = 4;

  @override
  SavedPdfModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return SavedPdfModel(
      id: fields[0] as String,
      fileName: fields[1] as String,
      filePath: fields[2] as String,
      fileSize: fields[3] as int,
      savedAt: fields[4] as DateTime,
      saveAnnotations: fields[5] as bool,
      strokesJson: fields[6] as String,
    );
  }

  @override
  void write(BinaryWriter writer, SavedPdfModel obj) {
    writer
      ..writeByte(7)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.fileName)
      ..writeByte(2)
      ..write(obj.filePath)
      ..writeByte(3)
      ..write(obj.fileSize)
      ..writeByte(4)
      ..write(obj.savedAt)
      ..writeByte(5)
      ..write(obj.saveAnnotations)
      ..writeByte(6)
      ..write(obj.strokesJson);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SavedPdfModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
