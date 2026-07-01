// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'palette_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class PaletteModelAdapter extends TypeAdapter<PaletteModel> {
  @override
  final int typeId = 0;

  @override
  PaletteModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return PaletteModel(
      id: fields[0] as String,
      colorValues: (fields[1] as List).cast<int>(),
      imagePath: fields[2] as String,
      createdAt: fields[3] as DateTime,
    );
  }

  @override
  void write(BinaryWriter writer, PaletteModel obj) {
    writer
      ..writeByte(4)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.colorValues)
      ..writeByte(2)
      ..write(obj.imagePath)
      ..writeByte(3)
      ..write(obj.createdAt);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PaletteModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
