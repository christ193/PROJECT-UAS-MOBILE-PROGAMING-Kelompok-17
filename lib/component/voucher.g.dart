part of 'voucher.dart';

class VoucherAdapter extends TypeAdapter<Voucher> {
  @override
  final int typeId = 11;

  @override
  Voucher read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return Voucher(
      code: fields[0] as String,
      description: fields[1] as String,
      isPercentage: fields[2] as bool,
      discountValue: (fields[3] as num).toDouble(),
      maxDiscount: (fields[4] as num).toDouble(),
      minSpend: fields[5] as int,
      validUntil: fields[6] as DateTime,
      isActive: fields[7] as bool,
    );
  }

  @override
  void write(BinaryWriter writer, Voucher obj) {
    writer
      ..writeByte(8)
      ..writeByte(0)
      ..write(obj.code)
      ..writeByte(1)
      ..write(obj.description)
      ..writeByte(2)
      ..write(obj.isPercentage)
      ..writeByte(3)
      ..write(obj.discountValue)
      ..writeByte(4)
      ..write(obj.maxDiscount)
      ..writeByte(5)
      ..write(obj.minSpend)
      ..writeByte(6)
      ..write(obj.validUntil)
      ..writeByte(7)
      ..write(obj.isActive);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
          other is VoucherAdapter &&
              runtimeType == other.runtimeType &&
              typeId == other.typeId;
}