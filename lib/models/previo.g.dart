// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'previo.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class PrevioAdapter extends TypeAdapter<Previo> {
  @override
  final int typeId = 0;

  @override
  Previo read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return Previo(
      id: fields[0] as String,
      referencia: fields[1] as String,
      fecha: fields[2] as DateTime,
      observaciones: fields[3] as String,
      fotos: (fields[4] as List).cast<String>(),
    );
  }

  @override
  void write(BinaryWriter writer, Previo obj) {
    writer
      ..writeByte(5)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.referencia)
      ..writeByte(2)
      ..write(obj.fecha)
      ..writeByte(3)
      ..write(obj.observaciones)
      ..writeByte(4)
      ..write(obj.fotos);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PrevioAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
