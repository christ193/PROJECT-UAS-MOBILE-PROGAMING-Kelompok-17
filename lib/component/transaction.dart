import 'package:hive/hive.dart';

part 'transaction.g.dart';

@HiveType(typeId: 1)
class TransactionItem extends HiveObject {
  @HiveField(0)
  String transactionId;

  @HiveField(1)
  DateTime date;

  @HiveField(2)
  int totalPrice;

  @HiveField(3)
  List<String> productNames;

  @HiveField(4)
  bool isTopUp;

  @HiveField(5)
  String paymentMethod;

  // EKSPEDISI & VOUCHER
  @HiveField(6)
  String expeditionInfo;

  @HiveField(7)
  int shippingCost;

  @HiveField(8)
  String voucherCode;

  @HiveField(9)
  int voucherDiscount;

  @HiveField(10)
  int subtotal;

  TransactionItem({
    required this.transactionId,
    required this.date,
    required this.totalPrice,
    required this.productNames,
    this.isTopUp = false,
    this.paymentMethod = 'Saldo Saya',
    this.expeditionInfo = '-',
    this.shippingCost = 0,
    this.voucherCode = '-',
    this.voucherDiscount = 0,
    this.subtotal = 0,
  });
}