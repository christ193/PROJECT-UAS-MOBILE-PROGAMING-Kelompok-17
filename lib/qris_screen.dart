import 'dart:async';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'component/theme.dart';

class QrisScreen extends StatefulWidget {
  final int amount;
  final String title;
  final String? description;

  const QrisScreen({
    super.key,
    required this.amount,
    this.title = 'Pembayaran QRIS',
    this.description,
  });

  @override
  State<QrisScreen> createState() => _QrisScreenState();
}

class _QrisScreenState extends State<QrisScreen> {
  // STATE TIMER
  static const int _initialSeconds = 300; // 5 Menit
  late int _secondsLeft;
  Timer? _timer;

  // STATE SCAN
  bool _isScanned = false;

  // LIFECYCLE
  @override
  void initState() {
    super.initState();
    _secondsLeft = _initialSeconds;
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) return;
      if (_secondsLeft <= 0) {
        t.cancel();
      } else {
        setState(() => _secondsLeft--);
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  // GETTER TIMER
  String get _timerText {
    final m = (_secondsLeft ~/ 60).toString().padLeft(2, '0');
    final s = (_secondsLeft % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  // HANDLER SIMULASI SCAN
  void _simulateScan() {
    setState(() => _isScanned = true);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Simulasi: Pembayaran Berhasil Terdeteksi!'),
        backgroundColor: Colors.green,
        duration: Duration(seconds: 2),
      ),
    );
  }

  // BUILD
  @override
  Widget build(BuildContext context) {
    final isExpired = _secondsLeft <= 0;
    final formatted = NumberFormat('#,###', 'id_ID').format(widget.amount);

    return ValueListenableBuilder<bool>(
      valueListenable: appIsDarkMode,
      builder: (context, isDark, _) {
        final bg = isDark
            ? const Color.fromARGB(255, 20, 28, 36)
            : const Color(0xFFF5F7FA);
        final cardColor = isDark
            ? const Color.fromARGB(255, 30, 40, 50)
            : Colors.white;
        final sub = isDark ? Colors.white70 : Colors.black54;

        return Scaffold(
          backgroundColor: bg,
          appBar: AppBar(title: Text(widget.title)),
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  _buildHeaderInfo(formatted, cardColor, sub),
                  const SizedBox(height: 20),
                  _buildQrCard(sub, isExpired),
                  const SizedBox(height: 24),
                  _buildPayButton(isExpired),
                  const SizedBox(height: 10),
                  _buildCancelButton(),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  // WIDGET: HEADER INFO
  Widget _buildHeaderInfo(String formatted, Color cardColor, Color sub) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Text('Total Pembayaran',
              style: TextStyle(fontSize: 13, color: sub)),
          const SizedBox(height: 6),
          Text(
            'Rp $formatted',
            style: const TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.bold,
              color: Color(0xFF2196F3),
            ),
          ),
          if (widget.description != null) ...[
            const SizedBox(height: 6),
            Text(
              widget.description!,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12, color: sub),
            ),
          ],
        ],
      ),
    );
  }

  // WIDGET: KARTU QR (LOKAL)
  Widget _buildQrCard(Color sub, bool isExpired) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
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
        children: [
          // Logo QRIS
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _qrisLetter('Q', Colors.red.shade700),
              _qrisLetter('R', Colors.red.shade700),
              _qrisLetter('I', Colors.orange.shade800),
              _qrisLetter('S', Colors.blue.shade800),
            ],
          ),
          const SizedBox(height: 6),
          const Text('QRIS',
              style: TextStyle(
                  fontSize: 10,
                  letterSpacing: 4,
                  color: Colors.grey)),
          const SizedBox(height: 16),

          // GAMBAR QRIS LOKAL
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.asset(
              'images/QRIS.jpg',
              width: 250,
              fit: BoxFit.contain,
              errorBuilder: (context, error, stackTrace) {
                return Container(
                  width: 250,
                  height: 250,
                  color: Colors.grey.shade200,
                  child: const Center(
                    child: Text(
                      'Gambar QRIS tidak ditemukan.\nPastikan file bernama QRIS.jpg ada di folder images/',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.red, fontSize: 12),
                    ),
                  ),
                );
              },
            ),
          ),

          const SizedBox(height: 16),
          Text(
            _isScanned
                ? 'Pembayaran Berhasil Terdeteksi'
                : 'Silakan scan gambar di atas menggunakan m-Banking Anda',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12,
              color: _isScanned ? Colors.green : sub,
              fontWeight: _isScanned ? FontWeight.bold : FontWeight.normal,
            ),
          ),

          // Tombol Simulasi
          if (!_isScanned)
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: TextButton.icon(
                onPressed: isExpired ? null : _simulateScan,
                icon: const Icon(Icons.qr_code_scanner, size: 18),
                label: const Text('Klik Jika Sudah Transfer'),
                style: TextButton.styleFrom(
                  foregroundColor: Colors.blue,
                ),
              ),
            ),

          const SizedBox(height: 14),
          _buildTimerBadge(isExpired),
        ],
      ),
    );
  }

  Widget _qrisLetter(String ch, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 2),
      child: Text(
        ch,
        style: TextStyle(
          color: color,
          fontSize: 32,
          fontWeight: FontWeight.w900,
        ),
      ),
    );
  }

  Widget _buildTimerBadge(bool isExpired) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: isExpired ? Colors.red.shade50 : Colors.orange.shade50,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isExpired ? Icons.error_outline : Icons.timer_outlined,
            size: 18,
            color: isExpired ? Colors.red : Colors.orange.shade800,
          ),
          const SizedBox(width: 6),
          Text(
            isExpired ? 'QR sudah kedaluwarsa' : 'Berlaku $_timerText',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: isExpired ? Colors.red : Colors.orange.shade900,
            ),
          ),
        ],
      ),
    );
  }

  // WIDGET: TOMBOL BAYAR
  Widget _buildPayButton(bool isExpired) {
    return SizedBox(
      width: double.infinity,
      height: 50,
      child: ElevatedButton.icon(
        style: ElevatedButton.styleFrom(
          backgroundColor: (isExpired || !_isScanned)
              ? Colors.grey.shade400
              : const Color(0xFF2196F3),
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        icon: const Icon(Icons.check_circle_outline),
        label: const Text(
          'Saya Sudah Membayar',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        onPressed: (isExpired || !_isScanned)
            ? null
            : () => Navigator.pop(context, true),
      ),
    );
  }

  // WIDGET: TOMBOL BATAL
  Widget _buildCancelButton() {
    return SizedBox(
      width: double.infinity,
      height: 46,
      child: OutlinedButton(
        style: OutlinedButton.styleFrom(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        onPressed: () => Navigator.pop(context, false),
        child: const Text('Batal'),
      ),
    );
  }
}