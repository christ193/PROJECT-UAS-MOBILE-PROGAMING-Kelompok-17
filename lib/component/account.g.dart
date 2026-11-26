part of 'account.dart';

class AccountAdapter extends TypeAdapter<Account> {
  @override
  final int typeId = 2;

  @override
  Account read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return Account(
      username: fields[0] as String,
      email: fields[1] as String,
      password: fields[2] as String,
      saldo: fields[3] as int,
      cartItems: (fields[4] as Map?)?.cast<String, int>(),
      wishlistProductIds: (fields[5] as List?)?.cast<String>(),
      transactions: (fields[6] as List?)?.cast<TransactionItem>(),
      isAdmin: fields[7] as bool? ?? false,
    );
  }

  @override
  void write(BinaryWriter writer, Account obj) {
    writer
      ..writeByte(8)
      ..writeByte(0)
      ..write(obj.username)
      ..writeByte(1)
      ..write(obj.email)
      ..writeByte(2)
      ..write(obj.password)
      ..writeByte(3)
      ..write(obj.saldo)
      ..writeByte(4)
      ..write(obj.cartItems)
      ..writeByte(5)
      ..write(obj.wishlistProductIds)
      ..writeByte(6)
      ..write(obj.transactions)
      ..writeByte(7)
      ..write(obj.isAdmin);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
          other is AccountAdapter &&
              runtimeType == other.runtimeType &&
              typeId == other.typeId;
}