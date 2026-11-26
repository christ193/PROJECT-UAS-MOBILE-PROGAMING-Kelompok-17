part of 'expedition.dart';

class ExpeditionAdapter extends TypeAdapter<Expedition> {
  @override
  final int typeId = 10;

  @override
  Expedition read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return Expedition(
      id: fields[0] as String,
      name: fields[1] as String,
      service: fields[2] as String,
      cost: fields[3] as int,
      etd: fields[4] as String,
    );
  }

  @override
  void write(BinaryWriter writer, Expedition obj) {
    writer
      ..writeByte(5)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.service)
      ..writeByte(3)
      ..write(obj.cost)
      ..writeByte(4)
      ..write(obj.etd);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
          other is ExpeditionAdapter &&
              runtimeType == other.runtimeType &&
              typeId == other.typeId;
}