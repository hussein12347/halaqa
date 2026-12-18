// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'meeting_models.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class MeetingHistoryModelAdapter extends TypeAdapter<MeetingHistoryModel> {
  @override
  final int typeId = 2;

  @override
  MeetingHistoryModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return MeetingHistoryModel(
      id: fields[0] as String,
      title: fields[1] as String,
      password: fields[2] as String,
      isHost: fields[3] as bool,
      joinedAt: fields[4] as DateTime,
    );
  }

  @override
  void write(BinaryWriter writer, MeetingHistoryModel obj) {
    writer
      ..writeByte(5)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.title)
      ..writeByte(2)
      ..write(obj.password)
      ..writeByte(3)
      ..write(obj.isHost)
      ..writeByte(4)
      ..write(obj.joinedAt);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MeetingHistoryModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class MeetingScheduleModelAdapter extends TypeAdapter<MeetingScheduleModel> {
  @override
  final int typeId = 3;

  @override
  MeetingScheduleModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return MeetingScheduleModel(
      id: fields[0] as String,
      title: fields[1] as String,
      password: fields[2] as String,
      hour: fields[3] as int,
      minute: fields[4] as int,
      recurrenceIndex: fields[5] as int,
      weekdays: (fields[6] as List).cast<int>(),
      monthDays: (fields[7] as List).cast<int>(),
      yearlyDates: (fields[8] as List).cast<String>(),
    );
  }

  @override
  void write(BinaryWriter writer, MeetingScheduleModel obj) {
    writer
      ..writeByte(9)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.title)
      ..writeByte(2)
      ..write(obj.password)
      ..writeByte(3)
      ..write(obj.hour)
      ..writeByte(4)
      ..write(obj.minute)
      ..writeByte(5)
      ..write(obj.recurrenceIndex)
      ..writeByte(6)
      ..write(obj.weekdays)
      ..writeByte(7)
      ..write(obj.monthDays)
      ..writeByte(8)
      ..write(obj.yearlyDates);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MeetingScheduleModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
