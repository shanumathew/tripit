// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'split_record.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class SplitRecordAdapter extends TypeAdapter<SplitRecord> {
  @override
  final int typeId = 3;

  @override
  SplitRecord read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return SplitRecord(
      id: fields[0] as String?,
      expenseId: fields[1] as String,
      memberId: fields[2] as String,
      amount: fields[3] as double,
    )..createdAt = fields[4] as DateTime;
  }

  @override
  void write(BinaryWriter writer, SplitRecord obj) {
    writer
      ..writeByte(5)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.expenseId)
      ..writeByte(2)
      ..write(obj.memberId)
      ..writeByte(3)
      ..write(obj.amount)
      ..writeByte(4)
      ..write(obj.createdAt);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SplitRecordAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
