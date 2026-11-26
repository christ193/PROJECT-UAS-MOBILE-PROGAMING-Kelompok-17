part of 'transaction.dart';

class TransactionItemAdapter extends TypeAdapter<TransactionItem> {
  @override
  final int typeId = 1;

  @override
  TransactionItem read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return TransactionItem(
      transactionId: fields[0] as String,
      date: fields[1] as DateTime,
      totalPrice: fields[2] as int,
      productNames: (fields[3] as List).cast<String>(),
      isTopUp: fields[4] as bool? ?? false,
      paymentMethod: fields[5] as String? ?? 'Saldo Saya',
      expeditionInfo: fields[6] as String? ?? '-',
      shippingCost: fields[7] as int? ?? 0,
      voucherCode: fields[8] as String? ?? '-',
      voucherDiscount: fields[9] as int? ?? 0,
      subtotal: fields[10] as int? ?? 0,
    );
  }

  @override
  void write(BinaryWriter writer, TransactionItem obj) {
    writer
      ..writeByte(11)
      ..writeByte(0)
      ..write(obj.transactionId)
      ..writeByte(1)
      ..write(obj.date)
      ..writeByte(2)
      ..write(obj.totalPrice)
      ..writeByte(3)
      ..write(obj.productNames)
      ..writeByte(4)
      ..write(obj.isTopUp)
      ..writeByte(5)
      ..write(obj.paymentMethod)
      ..writeByte(6)
      ..write(obj.expeditionInfo)
      ..writeByte(7)
      ..write(obj.shippingCost)
      ..writeByte(8)
      ..write(obj.voucherCode)
      ..writeByte(9)
      ..write(obj.voucherDiscount)
      ..writeByte(10)
      ..write(obj.subtotal);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
          other is TransactionItemAdapter &&
              runtimeType == other.runtimeType &&
              typeId == other.typeId;
}