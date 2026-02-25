// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'image_record_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class ImageRecordModelAdapter extends TypeAdapter<ImageRecordModel> {
  @override
  final int typeId = 1;

  @override
  ImageRecordModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return ImageRecordModel(
      id: fields[0] as String,
      filePath: fields[1] as String,
      timestamp: fields[2] as DateTime,
      batchId: fields[3] as String,
    );
  }

  @override
  void write(BinaryWriter writer, ImageRecordModel obj) {
    writer
      ..writeByte(4)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.filePath)
      ..writeByte(2)
      ..write(obj.timestamp)
      ..writeByte(3)
      ..write(obj.batchId);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ImageRecordModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
