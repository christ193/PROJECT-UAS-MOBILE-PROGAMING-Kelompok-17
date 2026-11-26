import 'package:hive/hive.dart';

part 'admin_stats.g.dart';

@HiveType(typeId: 20)
class AdminStats extends HiveObject {
  @HiveField(0)
  int totalRevenue;

  @HiveField(1)
  int totalOrders;

  @HiveField(2)
  int totalCustomers;

  @HiveField(3)
  int monthlyTarget;

  @HiveField(4)
  int dailyTarget;

  @HiveField(5)
  DateTime lastUpdated;

  AdminStats({
    required this.totalRevenue,
    required this.totalOrders,
    required this.totalCustomers,
    required this.monthlyTarget,
    required this.dailyTarget,
    required this.lastUpdated,
  });
}