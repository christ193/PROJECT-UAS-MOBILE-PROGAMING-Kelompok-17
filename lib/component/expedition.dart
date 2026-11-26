import 'package:hive/hive.dart';

part 'expedition.g.dart';

@HiveType(typeId: 10)
class Expedition extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String name;

  @HiveField(2)
  String service;

  @HiveField(3)
  int cost;

  @HiveField(4)
  String etd;

  Expedition({
    required this.id,
    required this.name,
    required this.service,
    required this.cost,
    required this.etd,
  });
}