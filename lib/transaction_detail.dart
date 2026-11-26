import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/intl.dart';

import 'component/product.dart';
import 'component/theme.dart';
import 'component/transaction.dart';

class TransactionDetailScreen extends StatefulWidget {
  final TransactionItem transaction;

  const TransactionDetailScreen({super.key, required this.transaction});

  @override
  State<TransactionDetailScreen> createState() => _TransactionDetailScreenState();
}

class _TransactionDetailScreenState extends State<TransactionDetailScreen> {
  // PERSISTENCE: Hive Box untuk menyimpan status rating (agar tidak bisa 2x)
  late Box _ratingBox;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _initData();
  }

  Future<void> _initData() async {
    // Membuka database lokal Hive
    _ratingBox = await Hive.openBox('ratings');
    if (mounted) setState(() => _isLoading = false);
  }

  // BUILD
  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return ValueListenableBuilder<bool>(
      valueListenable: appIsDarkMode,
      builder: (context, isDark, _) {
        final bg = isDark ? const Color.fromARGB(255, 20, 28, 36) : const Color(0xFFF5F7FA);
        final card = isDark ? const Color.fromARGB(255, 30, 40, 50) : Colors.white;
        final text = isDark ? Colors.white : Colors.black87;
        final sub = isDark ? Colors.white70 : Colors.black54;

        final trx = widget.transaction;

        return Scaffold(
          backgroundColor: bg,
          appBar: AppBar(
            title: const Text('Detail Transaksi', style: TextStyle(fontWeight: FontWeight.bold)),
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildTransactionInfoCard(trx, card, text, sub),
                const SizedBox(height: 16),
                _buildProductAndRatingCard(trx, card, text, sub, isDark),
                const SizedBox(height: 16),
                _buildPaymentSummaryCard(trx, card, text, sub),
              ],
            ),
          ),
        );
      },
    );
  }

  // WIDGET: INFO TRANSAKSI
  Widget _buildTransactionInfoCard(TransactionItem trx, Color card, Color text, Color sub) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: card, borderRadius: BorderRadius.circular(12)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(trx.transactionId, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: text)),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(color: Colors.green.shade100, borderRadius: BorderRadius.circular(6)),
                child: Text('Berhasil', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.green.shade800)),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(DateFormat('EEEE, dd MMMM yyyy, HH:mm', 'id_ID').format(trx.date), style: TextStyle(fontSize: 12, color: sub)),
          const Divider(height: 24),
          _buildInfoRow('Metode Pembayaran', trx.paymentMethod, text, sub),
          const SizedBox(height: 8),
          _buildInfoRow('Ekspedisi', trx.expeditionInfo, text, sub),
        ],
      ),
    );
  }

  // WIDGET: PRODUK & RATING
  Widget _buildProductAndRatingCard(TransactionItem trx, Color card, Color text, Color sub, bool isDark) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: card, borderRadius: BorderRadius.circular(12)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Produk', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: text)),
          const SizedBox(height: 12),
          ...trx.productNames.map((productName) {
            String cleanName = productName.replaceAll(RegExp(r'\s*\(\d+x\)'), '').trim();
            String ratingKey = '${trx.transactionId}_$cleanName';

            // PERSISTENCE: Cek status rating dari Hive
            bool isRated = _ratingBox.get(ratingKey, defaultValue: false);

            Product? product;
            try {
              product = Hive.box<Product>('products').values.firstWhere((p) => p.name.trim().toLowerCase() == cleanName.toLowerCase());
            } catch (_) {}

            return Container(
              margin: const EdgeInsets.only(bottom: 16),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                border: Border.all(color: sub.withOpacity(0.2)),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.check_circle, size: 18, color: Colors.blue),
                      const SizedBox(width: 8),
                      Expanded(child: Text(productName, style: TextStyle(color: text, fontSize: 14))),

                      // Tombol Beri Nilai / Status
                      isRated
                          ? Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(color: Colors.green.withOpacity(0.1), borderRadius: BorderRadius.circular(6)),
                        child: const Text('Sudah Dinilai', style: TextStyle(fontSize: 11, color: Colors.green, fontWeight: FontWeight.bold)),
                      )
                          : OutlinedButton(
                        onPressed: () => _showReviewDialog(context, cleanName, ratingKey),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.orange,
                          side: BorderSide(color: Colors.orange.shade300),
                          minimumSize: const Size(0, 32),
                        ),
                        child: const Text('Beri Nilai', style: TextStyle(fontSize: 11)),
                      )
                    ],
                  ),
                  // Menampilkan ulasan jika sudah dirating
                  if (isRated && product != null && product.review.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(color: isDark ? Colors.black26 : Colors.grey.shade100, borderRadius: BorderRadius.circular(6)),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(children: List.generate(5, (i) => Icon(i < product!.rating ? Icons.star : Icons.star_border, color: Colors.amber, size: 16))),
                          const SizedBox(height: 4),
                          Text('"${product.review}"', style: TextStyle(fontSize: 12, fontStyle: FontStyle.italic, color: sub)),
                        ],
                      ),
                    ),
                  ]
                ],
              ),
            );
          }).toList(),
        ],
      ),
    );
  }

  // WIDGET: RINCIAN PEMBAYARAN
  Widget _buildPaymentSummaryCard(TransactionItem trx, Color card, Color text, Color sub) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: card, borderRadius: BorderRadius.circular(12)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Rincian Pembayaran', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: text)),
          const SizedBox(height: 12),
          _buildPaymentRow('Subtotal', 'Rp ${NumberFormat('#,###', 'id_ID').format(trx.subtotal)}', text, sub),
          const SizedBox(height: 6),
          _buildPaymentRow('Ongkos Kirim', 'Rp ${NumberFormat('#,###', 'id_ID').format(trx.shippingCost)}', text, sub),
          if (trx.voucherDiscount > 0) ...[
            const SizedBox(height: 6),
            _buildPaymentRow('Voucher (${trx.voucherCode})', '- Rp ${NumberFormat('#,###', 'id_ID').format(trx.voucherDiscount)}', Colors.green, Colors.green),
          ],
          const Divider(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Total', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: text)),
              Text('Rp ${NumberFormat('#,###', 'id_ID').format(trx.totalPrice)}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Color(0xFF2196F3))),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value, Color text, Color sub) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: TextStyle(fontSize: 13, color: sub)),
        Text(value, style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: text)),
      ],
    );
  }

  Widget _buildPaymentRow(String label, String value, Color text, Color sub) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: TextStyle(fontSize: 13, color: sub)),
        Text(value, style: TextStyle(fontSize: 13, color: text)),
      ],
    );
  }

  // COLOUM MEMBERI RATING
  void _showReviewDialog(BuildContext context, String cleanProductName, String ratingKey) {
    int selectedRating = 5;
    final reviewCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
            builder: (context, setDialogState) {
              return AlertDialog(
                title: const Text('Review Produk', style: TextStyle(fontSize: 16)),
                content: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(cleanProductName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13), maxLines: 2, overflow: TextOverflow.ellipsis),
                    const SizedBox(height: 12),

                    // Bintang Rating
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(5, (index) {
                        return IconButton(
                          icon: Icon(index < selectedRating ? Icons.star : Icons.star_border, color: Colors.amber, size: 32),
                          onPressed: () => setDialogState(() => selectedRating = index + 1),
                        );
                      }),
                    ),
                    const SizedBox(height: 12),

                    // Kolom Ulasan
                    TextField(
                      controller: reviewCtrl,
                      maxLines: 3,
                      decoration: const InputDecoration(
                        hintText: 'Tulis ulasan Anda tentang produk ini...',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ],
                ),
                actions: [
                  TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
                  ElevatedButton(
                    onPressed: () {
                      // PERSISTENCE: Update Database Produk & Simpan Status Rating
                      final productBox = Hive.box<Product>('products');
                      for (var product in productBox.values) {
                        if (product.name.trim().toLowerCase() == cleanProductName.toLowerCase()) {
                          product.rating = selectedRating;
                          product.review = reviewCtrl.text.trim();
                          product.save();
                          break;
                        }
                      }

                      _ratingBox.put(ratingKey, true); // Simpan status ke Hive
                      Navigator.pop(context);
                      setState(() {});

                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Penilaian berhasil disimpan!'), backgroundColor: Colors.green),
                      );
                    },
                    child: const Text('Kirim'),
                  ),
                ],
              );
            }
        );
      },
    );
  }
}