// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'tasmee_error_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class TasmeeErrorModelAdapter extends TypeAdapter<TasmeeErrorModel> {
  @override
  final int typeId = 1;

  @override
  TasmeeErrorModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return TasmeeErrorModel(
      id: fields[0] as String,
      surah: fields[1] as int,
      verse: fields[2] as int,
      wordIndex: fields[3] as int,
      wordText: fields[4] as String,
      errorLabel: fields[5] as String,
      color: fields[6] as int,
      spokenText: fields[7] as String?,
      expectedText: fields[8] as String?,
      detailsText: fields[9] as String?,
    );
  }

  @override
  void write(BinaryWriter writer, TasmeeErrorModel obj) {
    writer
      ..writeByte(10)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.surah)
      ..writeByte(2)
      ..write(obj.verse)
      ..writeByte(3)
      ..write(obj.wordIndex)
      ..writeByte(4)
      ..write(obj.wordText)
      ..writeByte(5)
      ..write(obj.errorLabel)
      ..writeByte(6)
      ..write(obj.color)
      ..writeByte(7)
      ..write(obj.spokenText)
      ..writeByte(8)
      ..write(obj.expectedText)
      ..writeByte(9)
      ..write(obj.detailsText);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TasmeeErrorModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
