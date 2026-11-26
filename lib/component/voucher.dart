import 'package:hive/hive.dart';

part 'voucher.g.dart';

@HiveType(typeId: 11)
class Voucher extends HiveObject {
  @HiveField(0)
  String code;

  @HiveField(1)
  String description;

  @HiveField(2)
  bool isPercentage;

  @HiveField(3)
  double discountValue;

  @HiveField(4)
  double maxDiscount;

  @HiveField(5)
  int minSpend;

  @HiveField(6)
  DateTime validUntil;

  @HiveField(7)
  bool isActive;

  Voucher({
    required this.code,
    required this.description,
    required this.isPercentage,
    required this.discountValue,
    this.maxDiscount = 0,
    this.minSpend = 0,
    required this.validUntil,
    this.isActive = true,
  });

  // HITUNG DISKON
  int calculateDiscount(int subtotal) {
    if (subtotal < minSpend) return 0;
    if (isPercentage) {
      double raw = subtotal * (discountValue / 100);
      if (maxDiscount > 0 && raw > maxDiscount) raw = maxDiscount;
      return raw.round();
    } else {
      return discountValue.round().clamp(0, subtotal);
    }
  }

  // VALIDASI VOUCHER
  bool isValid(int subtotal) {
    if (!isActive) return false;
    if (DateTime.now().isAfter(validUntil)) return false;
    if (subtotal < minSpend) return false;
    return true;
  }
}