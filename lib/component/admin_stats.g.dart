part of 'admin_stats.dart';

class AdminStatsAdapter extends TypeAdapter<AdminStats> {
  @override
  final int typeId = 20;

  @override
  AdminStats read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++)
        reader.readByte(): reader.read(),
    };
    return AdminStats(
      totalRevenue: fields[0] as int,
      totalOrders: fields[1] as int,
      totalCustomers: fields[2] as int,
      monthlyTarget: fields[3] as int,
      dailyTarget: fields[4] as int,
      lastUpdated: fields[5] as DateTime,
    );
  }

  @override
  void write(BinaryWriter writer, AdminStats obj) {
    writer
      ..writeByte(6)
      ..writeByte(0)
      ..write(obj.totalRevenue)
      ..writeByte(1)
      ..write(obj.totalOrders)
      ..writeByte(2)
      ..write(obj.totalCustomers)
      ..writeByte(3)
      ..write(obj.monthlyTarget)
      ..writeByte(4)
      ..write(obj.dailyTarget)
      ..writeByte(5)
      ..write(obj.lastUpdated);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
          other is AdminStatsAdapter &&
              runtimeType == other.runtimeType &&
              typeId == other.typeId;
}