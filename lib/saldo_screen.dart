import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/intl.dart';

import 'component/account.dart';
import 'component/session.dart';
import 'component/theme.dart';
import 'topup.dart';
import 'transaction_detail.dart';

class SaldoScreen extends StatelessWidget {
  const SaldoScreen({super.key});

  // BUILD
  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: appIsDarkMode,
      builder: (context, isDarkMode, child) {
        final backgroundColor = isDarkMode
            ? const Color.fromARGB(255, 20, 28, 36)
            : const Color(0xFFF5F7FA);
        final cardColor = isDarkMode
            ? const Color.fromARGB(255, 30, 40, 50)
            : Colors.white;
        final textColor = isDarkMode ? Colors.white : Colors.black87;
        final subTextColor = isDarkMode ? Colors.white70 : Colors.black54;

        return Scaffold(
          backgroundColor: backgroundColor,
          appBar: AppBar(
            title: const Text(
              'Informasi Saldo',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          body: ValueListenableBuilder<Box<Account>>(
            valueListenable: Hive.box<Account>('accounts').listenable(),
            builder: (context, box, _) {
              final account = box.isEmpty
                  ? null
                  : (box.get(currentAccountKey.value) ??
                  box.values.first);
              final saldo = account?.saldo ?? 0;

              // FILTER: hanya transaksi yang dibayar pakai 'Saldo Saya'
              final transactions = account?.transactions
                  .where((trx) => trx.paymentMethod == 'Saldo Saya')
                  .toList()
                  .reversed
                  .toList() ??
                  [];

              return Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildSaldoBanner(context, saldo),
                    const SizedBox(height: 24),
                    Text(
                      'Riwayat Transaksi',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: textColor,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Expanded(
                      child: transactions.isEmpty
                          ? Center(
                        child: Text(
                          'Belum ada riwayat transaksi.',
                          style: TextStyle(color: subTextColor),
                        ),
                      )
                          : _buildTransactionList(
                          transactions,
                          cardColor,
                          textColor,
                          subTextColor),
                    ),
                  ],
                ),
              );
            },
          ),
        );
      },
    );
  }

  // WIDGET: BANNER SALDO
  Widget _buildSaldoBanner(BuildContext context, int saldo) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.blue.shade800, Colors.blue.shade500],
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(
            color: Colors.black26,
            blurRadius: 8,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Total Saldo Saya',
            style: TextStyle(color: Colors.white70, fontSize: 14),
          ),
          const SizedBox(height: 8),
          Text(
            'Rp ${NumberFormat('#,###', 'id_ID').format(saldo)}',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 28,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            height: 44,
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: Colors.blue.shade800,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              icon: const Icon(Icons.add_card),
              label: const Text(
                'Isi Saldo / Top Up',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                ),
              ),
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const TopUpScreen()),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // WIDGET: LIST TRANSAKSI
  Widget _buildTransactionList(
      List<dynamic> transactions,
      Color cardColor,
      Color textColor,
      Color subTextColor,
      ) {
    return ListView.builder(
      itemCount: transactions.length,
      itemBuilder: (context, index) {
        final trx = transactions[index];
        return _buildTransactionItem(
            context, trx, cardColor, textColor, subTextColor);
      },
    );
  }

  Widget _buildTransactionItem(
      BuildContext context,
      dynamic trx,
      Color cardColor,
      Color textColor,
      Color subTextColor,
      ) {
    final isTopUp = trx.isTopUp;
    final productTitle = trx.productNames.isNotEmpty
        ? trx.productNames.first
        : 'Belanja Produk';

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListTile(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => TransactionDetailScreen(transaction: trx),
          ),
        ),
        leading: CircleAvatar(
          backgroundColor: isTopUp
              ? const Color(0xFFE8F5E9)
              : const Color(0xFFFFEBEE),
          child: Icon(
            isTopUp ? Icons.add_circle_outline : Icons.shopping_bag_outlined,
            color: isTopUp ? Colors.green : Colors.red,
          ),
        ),
        title: Text(
          isTopUp ? 'Top Up Saldo' : productTitle,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: textColor,
            fontSize: 14,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Text(
          DateFormat('dd MMM yyyy, HH:mm').format(trx.date),
          style: TextStyle(fontSize: 12, color: subTextColor),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              isTopUp
                  ? '+ Rp ${NumberFormat('#,###', 'id_ID').format(trx.totalPrice)}'
                  : '- Rp ${NumberFormat('#,###', 'id_ID').format(trx.totalPrice)}',
              style: TextStyle(
                color: isTopUp ? Colors.green : Colors.red,
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
            ),
            const SizedBox(width: 4),
            Icon(Icons.chevron_right, color: Colors.grey.shade400),
          ],
        ),
      ),
    );
  }
}