import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'transaction.dart';
import 'theme.dart';

part 'account.g.dart';

@HiveType(typeId: 2)
class Account extends HiveObject {
  @HiveField(0)
  String username;

  @HiveField(1)
  String email;

  @HiveField(2)
  String password;

  @HiveField(3)
  int saldo;

  @HiveField(4)
  Map<String, int> cartItems;

  @HiveField(5)
  List<String> wishlistProductIds;

  @HiveField(6)
  List<TransactionItem> transactions;

  // Flag admin — hanya akun dengan isAdmin == true yang bisa akses Admin Dashboard
  @HiveField(7)
  bool isAdmin;

  Account({
    required this.username,
    required this.email,
    required this.password,
    this.saldo = 0,
    Map<String, int>? cartItems,
    List<String>? wishlistProductIds,
    List<TransactionItem>? transactions,
    this.isAdmin = false,
  })  : cartItems = cartItems ?? {},
        wishlistProductIds = wishlistProductIds ?? [],
        transactions = transactions ?? [];

  void toggleWishlist(String productId) {
    if (wishlistProductIds.contains(productId)) {
      wishlistProductIds.remove(productId);
    } else {
      wishlistProductIds.add(productId);
    }
    save();
  }

  void updateCartQty(String productId, int delta) {
    int currentQty = cartItems[productId] ?? 0;
    int newQty = currentQty + delta;

    if (newQty <= 0) {
      cartItems.remove(productId);
    } else {
      cartItems[productId] = newQty;
    }
    save();
  }

  bool addTransaction(int total, List<String> products) {
    if (saldo >= total) {
      saldo -= total;
      transactions.add(
        TransactionItem(
          transactionId: 'TRX-${DateTime.now().millisecondsSinceEpoch}',
          date: DateTime.now(),
          totalPrice: total,
          productNames: products,
        ),
      );
      cartItems.clear();
      save();
      return true;
    }
    return false;
  }
}