import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/intl.dart';

import 'component/account.dart';
import 'component/session.dart';
import 'component/theme.dart';
import 'component/transaction.dart';
import 'transaction_detail.dart';

class OrderHistoryScreen extends StatelessWidget {
  const OrderHistoryScreen({super.key});

// BUILD
  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: appIsDarkMode,
      builder: (context, isDark, _) {
        final bg = isDark ? const Color.fromARGB(255, 20, 28, 36) : const Color(0xFFF5F7FA);
        final cardColor = isDark ? const Color.fromARGB(255, 30, 40, 50) : Colors.white;
        final textColor = isDark ? Colors.white : Colors.black87;
        final sub = isDark ? Colors.white70 : Colors.black54;

        return Scaffold(
          backgroundColor: bg,
          appBar: AppBar(
            title: const Text('Riwayat Pesanan', style: TextStyle(fontWeight: FontWeight.bold)),
          ),
          body: ValueListenableBuilder<Box<Account>>(
            valueListenable: Hive.box<Account>('accounts').listenable(),
            builder: (context, box, _) {
              final account = box.isEmpty ? null : (box.get(currentAccountKey.value) ?? box.values.first);
              final transactions = account?.transactions.where((trx) => trx.isTopUp == false).toList().reversed.toList() ?? [];
// WIDGET: EMPTY STATE
              if (transactions.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.receipt_long_outlined, size: 64, color: Colors.grey.shade400),
                      const SizedBox(height: 16),
                      Text('Belum ada pesanan.', style: TextStyle(color: sub, fontSize: 16)),
                    ],
                  ),
                );
              }
// WIDGET: LIST TRANSAKSI
              return ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: transactions.length,
                itemBuilder: (context, index) {
                  final trx = transactions[index];
                  return _buildTransactionCard(context, trx, cardColor, textColor, sub);
                },
              );
            },
          ),
        );
      },
    );
  }
// WIDGET: KARTU TRANSAKSI
  Widget _buildTransactionCard(BuildContext context, TransactionItem trx, Color cardColor, Color textColor, Color sub) {
    final firstProduct = trx.productNames.isNotEmpty ? trx.productNames.first : 'Produk';
    final moreItems = trx.productNames.length > 1 ? ' +${trx.productNames.length - 1} lainnya' : '';
    final hasExpedition = trx.expeditionInfo != '-' && trx.expeditionInfo.isNotEmpty;
    final hasVoucher = trx.voucherCode != '-' && trx.voucherCode.isNotEmpty;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(12),
        boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 4, offset: Offset(0, 2))],
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => TransactionDetailScreen(transaction: trx)),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
             // HEADER TRANSAKSI
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(trx.transactionId, style: TextStyle(fontWeight: FontWeight.bold, color: textColor, fontSize: 14)),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(color: Colors.green.shade100, borderRadius: BorderRadius.circular(6)),
                    child: Text('Berhasil', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.green.shade800)),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(DateFormat('dd MMM yyyy, HH:mm').format(trx.date), style: TextStyle(fontSize: 12, color: sub)),
              const Divider(height: 20),
              // INFO PRODUK
              Text('$firstProduct$moreItems', style: TextStyle(color: textColor, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              // INFO EKSPEDISI & VOUCHER
              if (hasExpedition || hasVoucher)
                Row(
                  children: [
                    if (hasExpedition) ...[
                      const Icon(Icons.local_shipping, size: 12, color: Colors.blue),
                      const SizedBox(width: 4),
                      Text(trx.expeditionInfo, style: TextStyle(fontSize: 11, color: sub)),
                    ],
                    if (hasExpedition && hasVoucher) const SizedBox(width: 10),
                    if (hasVoucher) ...[
                      const Icon(Icons.local_offer, size: 12, color: Colors.orange),
                      const SizedBox(width: 4),
                      Text(trx.voucherCode, style: TextStyle(fontSize: 11, color: sub)),
                    ],
                  ],
                ),
              const SizedBox(height: 12),
              // TOTAL BELANJA
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Total Belanja', style: TextStyle(fontSize: 12, color: sub)),
                  Text(
                    'Rp ${NumberFormat('#,###', 'id_ID').format(trx.totalPrice)}',
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Color(0xFF2196F3)),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}