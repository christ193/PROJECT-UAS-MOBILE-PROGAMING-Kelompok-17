import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/intl.dart';

import 'component/account.dart';
import 'component/expedition.dart';
import 'component/product.dart';
import 'component/session.dart';
import 'component/theme.dart';
import 'component/transaction.dart';
import 'component/voucher.dart';
import 'expedition_selection_screen.dart';
import 'paysuccess.dart';
import 'qris_screen.dart';
import 'voucher_selection_screen.dart';

class CheckoutScreen extends StatefulWidget {
  final VoidCallback? onShopNowPressed;

  const CheckoutScreen({super.key, this.onShopNowPressed});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  // STATE PEMBAYARAN
  String selectedMethod = 'Saldo Saya';
  final TextEditingController _addressCtrl = TextEditingController();
  final TextEditingController _voucherCtrl = TextEditingController();
  DateTime? _deliveryDate;

  // STATE EKSPEDISI
  Expedition? selectedExpedition;

  // STATE VOUCHER
  Voucher? appliedVoucher;
  String? _voucherError;

  // DATA METODE PEMBAYARAN
  final List<Map<String, dynamic>> paymentMethods = [
    {
      'name': 'QRIS',
      'icon': Icons.qr_code_2,
      'type': 'Scan QR (semua bank/e-wallet)'
    },
    {
      'name': 'BCA Virtual Account',
      'icon': Icons.account_balance,
      'type': 'Bank Transfer'
    },
    {
      'name': 'Mandiri Virtual Account',
      'icon': Icons.account_balance,
      'type': 'Bank Transfer'
    },
    {
      'name': 'BRI Virtual Account',
      'icon': Icons.account_balance,
      'type': 'Bank Transfer'
    },
    {
      'name': 'GoPay',
      'icon': Icons.account_balance_wallet,
      'type': 'E-Wallet'
    },
    {
      'name': 'OVO',
      'icon': Icons.account_balance_wallet,
      'type': 'E-Wallet'
    },
    {
      'name': 'DANA',
      'icon': Icons.account_balance_wallet,
      'type': 'E-Wallet'
    },
    {
      'name': 'Indomaret / Alfamart',
      'icon': Icons.store,
      'type': 'Retail'
    },
  ];

  // LIFECYCLE
  @override
  void initState() {
    super.initState();
    final expBox = Hive.box<Expedition>('expeditions');
    if (expBox.isNotEmpty) {
      selectedExpedition = expBox.values.first;
    }
  }

  @override
  void dispose() {
    _addressCtrl.dispose();
    _voucherCtrl.dispose();
    super.dispose();
  }

  // HANDLER DATE PICKER
  Future<void> _pickDeliveryDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _deliveryDate ?? now.add(const Duration(days: 1)),
      firstDate: now,
      lastDate: now.add(const Duration(days: 30)),
      helpText: 'Pilih Tanggal Pengiriman',
    );
    if (picked != null) {
      setState(() => _deliveryDate = picked);
    }
  }

  // FORMAT TANGGAL
  String _formatTanggalAman(DateTime date) {
    try {
      return DateFormat('EEEE, dd MMMM yyyy', 'id_ID').format(date);
    } catch (_) {
      return DateFormat('dd/MM/yyyy').format(date);
    }
  }

  // HANDLER PILIH EKSPEDISI
  Future<void> _pickExpedition() async {
    final id = await Navigator.push<String>(
      context,
      MaterialPageRoute(
        builder: (_) => ExpeditionSelectionScreen(
          selectedId: selectedExpedition?.id,
        ),
      ),
    );
    if (id != null) {
      final exp = Hive.box<Expedition>('expeditions').get(id);
      if (exp != null) setState(() => selectedExpedition = exp);
    }
  }

  // HANDLER PILIH VOUCHER
  Future<void> _openVoucherPicker(int subtotal) async {
    final code = await Navigator.push<String>(
      context,
      MaterialPageRoute(
        builder: (_) => VoucherSelectionScreen(
          subtotal: subtotal,
          selectedCode: appliedVoucher?.code,
        ),
      ),
    );
    if (code != null) await _applyVoucher(code, subtotal);
  }

  Future<void> _applyVoucher(String code, int subtotal) async {
    if (code.trim().isEmpty) {
      setState(() {
        appliedVoucher = null;
        _voucherError = null;
      });
      return;
    }

    final box = Hive.box<Voucher>('vouchers');
    Voucher? found;
    for (final v in box.values) {
      if (v.code.toUpperCase() == code.trim().toUpperCase()) {
        found = v;
        break;
      }
    }

    if (found == null) {
      setState(() => _voucherError = 'Kode voucher tidak ditemukan');
      return;
    }

    if (!found.isValid(subtotal)) {
      setState(() => _voucherError = 'Voucher tidak memenuhi syarat');
      return;
    }

    setState(() {
      appliedVoucher = found;
      _voucherError = null;
      _voucherCtrl.text = found!.code;
    });
  }

  void _removeVoucher() {
    setState(() {
      appliedVoucher = null;
      _voucherCtrl.clear();
      _voucherError = null;
    });
  }

  // PROSES PEMBAYARAN
  Future<void> _processPayment(
      Account? account,
      List<Product> cartItems,
      int subtotal,
      ) async {
    if (cartItems.isEmpty) return;

    if (_addressCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Alamat pengiriman wajib diisi'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final shipping = selectedExpedition?.cost ?? 0;
    final discount = appliedVoucher?.calculateDiscount(subtotal) ?? 0;
    final int totalPrice = subtotal + shipping - discount;

    // Cek hanya kalau total NEGATIF (dampak bug/overshoot)
    if (totalPrice < 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Total pembayaran tidak valid'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    // QRIS: hanya diproses kalau totalnya > 0
    if (selectedMethod == 'QRIS' && totalPrice > 0) {
      final paid = await Navigator.push<bool>(
        context,
        MaterialPageRoute(
          builder: (_) => QrisScreen(
            amount: totalPrice,
            title: 'Pembayaran QRIS',
            description: 'Scan untuk membayar pesananmu',
          ),
        ),
      );
      if (paid != true) return;
    }

    // Saldo Saya: hanya dipotong kalau totalnya > 0
    if (selectedMethod == 'Saldo Saya' && totalPrice > 0) {
      if (account == null || account.saldo < totalPrice) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
                'Saldo Anda tidak cukup untuk melakukan transaksi ini.'),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }
      account.saldo -= totalPrice;
    }

    // Catat transaksi (termasuk kalau total Rp 0 / gratis)
    if (account != null) {
      final List<String> productNames =
      cartItems.map((e) => '${e.name} (${e.qty}x)').toList();

      account.transactions.add(TransactionItem(
        transactionId: 'TRX-${DateTime.now().millisecondsSinceEpoch}',
        date: DateTime.now(),
        totalPrice: totalPrice,
        productNames: productNames,
        isTopUp: false,
        paymentMethod: selectedMethod,
        expeditionInfo: selectedExpedition == null
            ? '-'
            : '${selectedExpedition!.name} ${selectedExpedition!.service}',
        shippingCost: shipping,
        voucherCode: appliedVoucher?.code ?? '-',
        voucherDiscount: discount,
        subtotal: subtotal,
      ));
      account.save();
    }

    // Reset qty di keranjang
    for (var item in cartItems) {
      item.qty = 0;
      item.save();
    }

    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => PaymentSuccessScreen(
          totalPrice: totalPrice,
          paymentMethod: selectedMethod,
          onShopNowPressed: widget.onShopNowPressed,
        ),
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
              'Pembayaran Checkout',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          body: ValueListenableBuilder<Box<Product>>(
            valueListenable: Hive.box<Product>('products').listenable(),
            builder: (context, productBox, _) {
              final cartItems =
              productBox.values.where((item) => item.qty > 0).toList();

              int subtotal = 0;
              for (var item in cartItems) {
                subtotal += (item.price * item.qty);
              }

              final int shippingCost = selectedExpedition?.cost ?? 0;
              final int voucherDiscount =
                  appliedVoucher?.calculateDiscount(subtotal) ?? 0;
              final int totalPrice =
                  subtotal + shippingCost - voucherDiscount;

              return ValueListenableBuilder<Box<Account>>(
                valueListenable: Hive.box<Account>('accounts').listenable(),
                builder: (context, accountBox, _) {
                  final account = accountBox.isEmpty
                      ? null
                      : (accountBox.get(currentAccountKey.value) ??
                      accountBox.values.first);
                  final int userSaldo = account?.saldo ?? 0;
                  final bool hasEnoughSaldo = userSaldo >= totalPrice;

                  return SingleChildScrollView(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildAddressSection(
                            cardColor, textColor, subTextColor),
                        const SizedBox(height: 16),
                        _buildDateSection(cardColor, textColor, subTextColor,
                            isDarkMode),
                        const SizedBox(height: 16),
                        _buildExpeditionSection(
                            cardColor, textColor, subTextColor),
                        const SizedBox(height: 16),
                        _buildVoucherSection(cardColor, textColor,
                            subTextColor, subtotal, voucherDiscount),
                        const SizedBox(height: 16),
                        _buildSummarySection(
                          cardColor,
                          textColor,
                          subTextColor,
                          cartItems,
                          subtotal,
                          shippingCost,
                          voucherDiscount,
                          totalPrice,
                        ),
                        const SizedBox(height: 20),
                        _buildPaymentMethods(
                          cardColor,
                          textColor,
                          subTextColor,
                          isDarkMode,
                          userSaldo,
                          hasEnoughSaldo,
                          totalPrice,
                        ),
                        const SizedBox(height: 24),
                        _buildPayButton(account, cartItems, totalPrice),
                      ],
                    ),
                  );
                },
              );
            },
          ),
        );
      },
    );
  }

  // WIDGET: ALAMAT
  Widget _buildAddressSection(Color card, Color text, Color sub) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: card,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            const Icon(Icons.location_on, color: Colors.blue),
            const SizedBox(width: 8),
            Text(
              'Alamat Pengiriman',
              style: TextStyle(fontWeight: FontWeight.bold, color: text),
            ),
          ]),
          const SizedBox(height: 8),
          TextField(
            controller: _addressCtrl,
            maxLines: 2,
            style: TextStyle(color: text),
            decoration: InputDecoration(
              hintText: 'Nama jalan, no rumah, kota, kode pos...',
              hintStyle: TextStyle(color: sub, fontSize: 12),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // WIDGET: JADWAL PENGIRIMAN
  Widget _buildDateSection(
      Color card, Color text, Color sub, bool isDark) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: card,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            const Icon(Icons.calendar_today, color: Colors.blue),
            const SizedBox(width: 8),
            Text(
              'Jadwal Pengiriman',
              style: TextStyle(fontWeight: FontWeight.bold, color: text),
            ),
          ]),
          const SizedBox(height: 8),
          InkWell(
            onTap: _pickDeliveryDate,
            borderRadius: BorderRadius.circular(10),
            child: Container(
              padding:
              const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
              decoration: BoxDecoration(
                border: Border.all(
                  color: isDark
                      ? Colors.grey.shade600
                      : Colors.grey.shade400,
                ),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    _deliveryDate == null
                        ? 'Pilih tanggal pengiriman'
                        : _formatTanggalAman(_deliveryDate!),
                    style: TextStyle(
                      color: _deliveryDate == null ? sub : text,
                    ),
                  ),
                  Icon(Icons.date_range, color: sub),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // WIDGET: EKSPEDISI
  Widget _buildExpeditionSection(Color card, Color text, Color sub) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: card,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            const Icon(Icons.local_shipping, color: Colors.blue),
            const SizedBox(width: 8),
            Text(
              'Ekspedisi',
              style: TextStyle(fontWeight: FontWeight.bold, color: text),
            ),
          ]),
          const SizedBox(height: 8),
          InkWell(
            onTap: _pickExpedition,
            borderRadius: BorderRadius.circular(10),
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.blue.shade200),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                children: [
                  const Icon(Icons.local_shipping_outlined,
                      color: Colors.blue, size: 28),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          selectedExpedition == null
                              ? 'Pilih ekspedisi'
                              : '${selectedExpedition!.name} - ${selectedExpedition!.service}',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: text,
                          ),
                        ),
                        if (selectedExpedition != null)
                          Text(
                            'Estimasi ${selectedExpedition!.etd} • Rp ${NumberFormat('#,###', 'id_ID').format(selectedExpedition!.cost)}',
                            style: TextStyle(fontSize: 12, color: sub),
                          ),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right, color: Colors.blue),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // WIDGET: VOUCHER
  Widget _buildVoucherSection(
      Color card,
      Color text,
      Color sub,
      int subtotal,
      int discount,
      ) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: card,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            const Icon(Icons.local_offer, color: Colors.orange),
            const SizedBox(width: 8),
            Text(
              'Voucher',
              style: TextStyle(fontWeight: FontWeight.bold, color: text),
            ),
          ]),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _voucherCtrl,
                  style: TextStyle(color: text),
                  decoration: InputDecoration(
                    hintText: 'Masukkan kode voucher',
                    hintStyle: TextStyle(color: sub, fontSize: 12),
                    isDense: true,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    errorText: _voucherError,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF2196F3),
                  foregroundColor: Colors.white,
                ),
                onPressed: () => _applyVoucher(_voucherCtrl.text, subtotal),
                child: const Text('Pakai'),
              ),
              const SizedBox(width: 4),
              IconButton(
                tooltip: 'Pilih voucher',
                icon: const Icon(Icons.list_alt, color: Colors.blue),
                onPressed: () => _openVoucherPicker(subtotal),
              ),
            ],
          ),
          if (appliedVoucher != null) ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.green.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  const Icon(Icons.check_circle,
                      color: Colors.green, size: 18),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      'Voucher ${appliedVoucher!.code} — hemat Rp ${NumberFormat('#,###', 'id_ID').format(discount)}',
                      style: const TextStyle(
                        color: Colors.green,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, size: 16),
                    onPressed: _removeVoucher,
                    color: Colors.green,
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  // WIDGET: RINGKASAN
  Widget _buildSummarySection(
      Color card,
      Color text,
      Color sub,
      List<Product> cartItems,
      int subtotal,
      int shippingCost,
      int voucherDiscount,
      int totalPrice,
      ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Ringkasan Pesanan',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: text,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: card,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            children: [
              ...cartItems.map(
                    (item) => Padding(
                  padding: const EdgeInsets.only(bottom: 8.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          '${item.name} (${item.qty}x)',
                          style: TextStyle(color: text),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Text(
                        'Rp ${NumberFormat('#,###', 'id_ID').format(item.price * item.qty)}',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: text,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const Divider(),
              _summaryRow(
                'Subtotal',
                'Rp ${NumberFormat('#,###', 'id_ID').format(subtotal)}',
                sub,
                text,
              ),
              const SizedBox(height: 6),
              _summaryRow(
                'Ongkos Kirim (${selectedExpedition?.name ?? '-'})',
                'Rp ${NumberFormat('#,###', 'id_ID').format(shippingCost)}',
                sub,
                text,
              ),
              if (voucherDiscount > 0) ...[
                const SizedBox(height: 6),
                _summaryRow(
                  'Diskon Voucher',
                  '- Rp ${NumberFormat('#,###', 'id_ID').format(voucherDiscount)}',
                  Colors.green,
                  Colors.green,
                ),
              ],
              const SizedBox(height: 8),
              const Divider(),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Total Tagihan',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                      color: text,
                    ),
                  ),
                  Text(
                    'Rp ${NumberFormat('#,###', 'id_ID').format(totalPrice)}',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                      color: Color(0xFF2196F3),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _summaryRow(
      String label, String value, Color labelColor, Color valColor) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: TextStyle(color: labelColor)),
        Text(value, style: TextStyle(color: valColor)),
      ],
    );
  }

  // WIDGET: METODE PEMBAYARAN
  Widget _buildPaymentMethods(
      Color card,
      Color text,
      Color sub,
      bool isDark,
      int userSaldo,
      bool hasEnoughSaldo,
      int totalPrice,
      ) {
    // Kalau total Rp 0 (voucher 100%), opsi saldo dianggap "cukup"
    final bool saldoCukup = totalPrice == 0 || hasEnoughSaldo;
    final String saldoSubtitle = totalPrice == 0
        ? 'Gratis (voucher 100%)'
        : (hasEnoughSaldo
        ? 'Saldo mencukupi'
        : 'Saldo tidak mencukupi untuk transaksi ini');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Metode Pembayaran',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: text,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            color: card,
            borderRadius: BorderRadius.circular(12),
          ),
          child: RadioListTile<String>(
            value: 'Saldo Saya',
            groupValue: selectedMethod,
            activeColor: Colors.blue,
            title: Text(
              'Saldo Saya (Rp ${NumberFormat('#,###', 'id_ID').format(userSaldo)})',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: saldoCukup ? text : Colors.grey,
              ),
            ),
            subtitle: Text(
              saldoSubtitle,
              style: TextStyle(
                fontSize: 12,
                color: totalPrice == 0
                    ? Colors.green
                    : (hasEnoughSaldo ? Colors.green : Colors.red),
              ),
            ),
            secondary: Icon(
              Icons.account_balance_wallet,
              color: saldoCukup ? const Color(0xFF4CAF50) : Colors.grey,
            ),
            onChanged: saldoCukup
                ? (val) {
              if (val != null) setState(() => selectedMethod = val);
            }
                : null,
          ),
        ),
        const SizedBox(height: 12),
        Container(
          decoration: BoxDecoration(
            color: card,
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
                            color: text,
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
                      style: TextStyle(fontSize: 12, color: sub),
                    ),
                    secondary: Icon(
                      icon,
                      color: isQris ? Colors.green.shade700 : Colors.blue,
                    ),
                    onChanged: (val) {
                      if (val != null) setState(() => selectedMethod = val);
                    },
                  ),
                  if (method != paymentMethods.last)
                    Divider(
                      height: 1,
                      color: isDark
                          ? Colors.grey.shade800
                          : Colors.grey.shade200,
                    ),
                ],
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  // WIDGET: TOMBOL BAYAR
  Widget _buildPayButton(
      Account? account, List<Product> cartItems, int totalPrice) {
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
        onPressed: () {
          int subtotal = 0;
          for (var item in cartItems) {
            subtotal += (item.price * item.qty);
          }
          _processPayment(account, cartItems, subtotal);
        },
        child: Text(
          totalPrice == 0
              ? 'Konfirmasi Gratis'
              : 'Bayar Sekarang (Rp ${NumberFormat('#,###', 'id_ID').format(totalPrice)})',
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}