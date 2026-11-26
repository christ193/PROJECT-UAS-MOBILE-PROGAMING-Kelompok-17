import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'component/theme.dart';

class PaymentSuccessScreen extends StatelessWidget {
  final int totalPrice;
  final String paymentMethod;
  final VoidCallback? onShopNowPressed;

  const PaymentSuccessScreen({
    super.key,
    required this.totalPrice,
    required this.paymentMethod,
    this.onShopNowPressed,
  });

  // HANDLER KEMBALI KE BERANDA
  void _backToHome(BuildContext context) {
    Navigator.pop(context);
    if (onShopNowPressed != null) {
      onShopNowPressed!();
    }
  }

  // BUILD
  @override
  Widget build(BuildContext context) {
    final formattedPrice =
    NumberFormat('#,###', 'id_ID').format(totalPrice);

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
          body: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24.0),
              child: Container(
                padding: const EdgeInsets.all(24.0),
                decoration: BoxDecoration(
                  color: cardColor,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: const [
                    BoxShadow(
                      color: Colors.black12,
                      blurRadius: 10,
                      offset: Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _buildCheckIcon(),
                    const SizedBox(height: 20),
                    _buildSuccessTitle(textColor),
                    const SizedBox(height: 8),
                    _buildSuccessSubtitle(subTextColor),
                    const SizedBox(height: 20),
                    _buildReceiptCard(formattedPrice, isDarkMode,
                        subTextColor, textColor),
                    const SizedBox(height: 28),
                    _buildBackButton(context),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  // WIDGET: IKON CHECK
  Widget _buildCheckIcon() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: const BoxDecoration(
        color: Color(0xFFE8F5E9),
        shape: BoxShape.circle,
      ),
      child: const Icon(
        Icons.check_circle_rounded,
        color: Colors.green,
        size: 72,
      ),
    );
  }

  // WIDGET: JUDUL SUKSES
  Widget _buildSuccessTitle(Color textColor) {
    return Text(
      'Pembayaran Berhasil!',
      style: TextStyle(
        fontSize: 22,
        fontWeight: FontWeight.bold,
        color: textColor,
      ),
    );
  }

  // WIDGET: SUBJUDUL
  Widget _buildSuccessSubtitle(Color subTextColor) {
    return Text(
      'Terima kasih telah berbelanja di Shop-A-Lots.',
      textAlign: TextAlign.center,
      style: TextStyle(fontSize: 14, color: subTextColor),
    );
  }

  // WIDGET: KARTU RECEIPT
  Widget _buildReceiptCard(
      String formattedPrice,
      bool isDarkMode,
      Color subTextColor,
      Color textColor,
      ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDarkMode
            ? const Color.fromARGB(255, 45, 55, 65)
            : const Color(0xFFF0F4F8),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          _receiptRow('Total Pembayaran', 'Rp $formattedPrice',
              subTextColor, textColor),
          const SizedBox(height: 8),
          _receiptRow(
              'Metode Pembayaran', paymentMethod, subTextColor, textColor),
        ],
      ),
    );
  }

  Widget _receiptRow(String label, String value, Color sub, Color text) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: TextStyle(color: sub)),
        Text(
          value,
          style: TextStyle(fontWeight: FontWeight.bold, color: text),
        ),
      ],
    );
  }

  // WIDGET: TOMBOL KEMBALI
  Widget _buildBackButton(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 48,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF2196F3),
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
        onPressed: () => _backToHome(context),
        child: const Text(
          'Kembali ke Beranda',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}