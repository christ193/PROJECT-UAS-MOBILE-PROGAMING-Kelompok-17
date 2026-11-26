import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/intl.dart';

import 'component/account.dart';
import 'component/session.dart';
import 'component/theme.dart';
import 'component/transaction.dart';
import 'qris_screen.dart';

class TopUpScreen extends StatefulWidget {
  const TopUpScreen({super.key});

  @override
  State<TopUpScreen> createState() => _TopUpScreenState();
}

class _TopUpScreenState extends State<TopUpScreen> {
  // STATE INPUT NOMINAL
  final TextEditingController _amountController = TextEditingController();
  int? selectedNominal;

  // STATE METODE PEMBAYARAN
  String selectedMethod = 'BCA Virtual Account';

  // DATA NOMINAL CEPAT
  final List<int> nominalOptions = [
    25000, 50000, 100000, 250000, 500000, 1000000,
  ];

  // DATA METODE PEMBAYARAN
  final List<Map<String, dynamic>> paymentMethods = [
    {'name': 'QRIS', 'icon': Icons.qr_code_2, 'type': 'Scan QR (semua bank/e-wallet)'},
    {'name': 'BCA Virtual Account', 'icon': Icons.account_balance, 'type': 'Bank Transfer'},
    {'name': 'Mandiri Virtual Account', 'icon': Icons.account_balance, 'type': 'Bank Transfer'},
    {'name': 'BRI Virtual Account', 'icon': Icons.account_balance, 'type': 'Bank Transfer'},
    {'name': 'GoPay', 'icon': Icons.account_balance_wallet, 'type': 'E-Wallet'},
    {'name': 'OVO', 'icon': Icons.account_balance_wallet, 'type': 'E-Wallet'},
    {'name': 'DANA', 'icon': Icons.account_balance_wallet, 'type': 'E-Wallet'},
    {'name': 'Indomaret / Alfamart', 'icon': Icons.store, 'type': 'Retail'},
  ];

  // LIFECYCLE
  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  // HANDLER PROSES TOP UP
  Future<void> _processTopUp() async {
    int amount = selectedNominal ?? int.tryParse(_amountController.text) ?? 0;

    if (amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Masukkan atau pilih nominal top-up yang valid'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    if (selectedMethod == 'QRIS') {
      final paid = await Navigator.push<bool>(
        context,
        MaterialPageRoute(
          builder: (_) => QrisScreen(
            amount: amount,
            title: 'Top Up via QRIS',
            description: 'Scan untuk menambah saldo',
          ),
        ),
      );
      if (paid != true) return;
    }

    final box = Hive.box<Account>('accounts');
    final account = box.isEmpty
        ? null
        : (box.get(currentAccountKey.value) ?? box.values.first);

    if (account != null) {
      account.saldo += amount;
      account.transactions.add(
        TransactionItem(
          transactionId: 'TRX-${DateTime.now().millisecondsSinceEpoch}',
          date: DateTime.now(),
          totalPrice: amount,
          productNames: ['Top Up Saldo via $selectedMethod'],
          isTopUp: true,
        ),
      );
      account.save();
    }

    final formattedAmount = NumberFormat('#,###', 'id_ID').format(amount);
    if (!mounted) return;
    _showSuccessDialog(formattedAmount);
  }

  // HANDLER DIALOG SUKSES
  void _showSuccessDialog(String formattedAmount) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16)),
        title: const Row(
          children: [
            Icon(Icons.check_circle, color: Colors.green, size: 28),
            SizedBox(width: 8),
            Text('Top-Up Berhasil!'),
          ],
        ),
        content: Text(
          'Saldo sebesar Rp $formattedAmount berhasil ditambahkan via $selectedMethod.',
        ),
        actions: [
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context);
            },
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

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
              'Top Up Saldo',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildNominalSection(cardColor, textColor),
                const SizedBox(height: 20),
                Text(
                  'Metode Pembayaran',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: textColor,
                  ),
                ),
                const SizedBox(height: 10),
                _buildPaymentMethodSection(
                    cardColor, textColor, subTextColor, isDarkMode),
                const SizedBox(height: 24),
                _buildPayButton(),
              ],
            ),
          ),
        );
      },
    );
  }

  // WIDGET: INPUT NOMINAL
  Widget _buildNominalSection(Color cardColor, Color textColor) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Pilih atau Masukkan Nominal',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: textColor,
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _amountController,
            keyboardType: TextInputType.number,
            style: TextStyle(color: textColor),
            decoration: InputDecoration(
              prefixText: 'Rp ',
              prefixStyle: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
              hintText: '0',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            onChanged: (_) {
              setState(() => selectedNominal = null);
            },
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: nominalOptions.map((nominal) {
              final isSelected = selectedNominal == nominal;
              return ChoiceChip(
                label: Text(
                  'Rp ${NumberFormat('#,###', 'id_ID').format(nominal)}',
                ),
                selected: isSelected,
                selectedColor: Colors.blue,
                labelStyle: TextStyle(
                  color: isSelected ? Colors.white : textColor,
                  fontWeight: isSelected
                      ? FontWeight.bold
                      : FontWeight.normal,
                ),
                onSelected: (selected) {
                  setState(() {
                    selectedNominal = selected ? nominal : null;
                    _amountController.text =
                    selected ? nominal.toString() : '';
                  });
                },
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  // WIDGET: RADIO METODE PEMBAYARAN
  Widget _buildPaymentMethodSection(
      Color cardColor, Color textColor, Color subTextColor, bool isDarkMode) {
    return Container(
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: paymentMethods.map((method) {
          final name = method['name'] as String;
          final icon = method['icon'] as IconData;
          final type = method['type'] as String;
          final isQris = name == 'QRIS';

          return Column(
            children: [
              RadioListTile<String>(
                value: name,
                groupValue: selectedMethod,
                activeColor: Colors.blue,
                title: Row(
                  children: [
                    Text(
                      name,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: textColor,
                      ),
                    ),
                    if (isQris) ...[
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: Colors.green.shade100,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          'POPULER',
                          style: TextStyle(
                            fontSize: 9,
                            fontWeight: FontWeight.bold,
                            color: Colors.green.shade800,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                subtitle: Text(
                  type,
                  style: TextStyle(fontSize: 12, color: subTextColor),
                ),
                secondary: Icon(
                  icon,
                  color:
                  isQris ? Colors.green.shade700 : Colors.blue,
                ),
                onChanged: (val) {
                  if (val != null) setState(() => selectedMethod = val);
                },
              ),
              if (method != paymentMethods.last)
                Divider(
                  height: 1,
                  color: isDarkMode
                      ? Colors.grey.shade800
                      : Colors.grey.shade200,
                ),
            ],
          );
        }).toList(),
      ),
    );
  }

  // WIDGET: TOMBOL BAYAR
  Widget _buildPayButton() {
    return SizedBox(
      width: double.infinity,
      height: 50,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF2196F3),
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
        onPressed: _processTopUp,
        child: const Text(
          'Bayar Sekarang',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}