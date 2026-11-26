import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/intl.dart';

import 'component/theme.dart';
import 'component/voucher.dart';

class VoucherSelectionScreen extends StatelessWidget {
  final int subtotal;
  final String? selectedCode;

  const VoucherSelectionScreen({
    super.key,
    required this.subtotal,
    this.selectedCode,
  });

  // BUILD
  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: appIsDarkMode,
      builder: (context, isDark, _) {
        final bg = isDark
            ? const Color.fromARGB(255, 20, 28, 36)
            : const Color(0xFFF5F7FA);
        final card = isDark
            ? const Color.fromARGB(255, 30, 40, 50)
            : Colors.white;
        final text = isDark ? Colors.white : Colors.black87;
        final sub = isDark ? Colors.white70 : Colors.black54;

        return Scaffold(
          backgroundColor: bg,
          appBar: AppBar(
            title: const Text('Pilih Voucher'),
            actions: [
              if (selectedCode != null)
                IconButton(
                  tooltip: 'Hapus voucher',
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () => Navigator.of(context).pop(''),
                ),
            ],
          ),
          body: SafeArea(
            child: ValueListenableBuilder<Box<Voucher>>(
              valueListenable: Hive.box<Voucher>('vouchers').listenable(),
              builder: (context, box, _) {
                final vouchers = box.values.toList();

                if (vouchers.isEmpty) {
                  return _buildEmptyState(text, sub);
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: vouchers.length + 1,
                  itemBuilder: (context, i) {
                    if (i == 0) {
                      return _buildHeaderInfo(text, sub, vouchers.length);
                    }
                    return _buildVoucherTile(
                        context, vouchers[i - 1], text, sub, card);
                  },
                );
              },
            ),
          ),
        );
      },
    );
  }

  // WIDGET: HEADER INFO
  Widget _buildHeaderInfo(Color text, Color sub, int count) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Subtotal Belanja',
            style: TextStyle(fontSize: 12, color: sub),
          ),
          const SizedBox(height: 4),
          Text(
            'Rp ${NumberFormat('#,###', 'id_ID').format(subtotal)}',
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Color(0xFF2196F3),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '$count voucher tersedia',
            style: TextStyle(fontSize: 12, color: sub),
          ),
        ],
      ),
    );
  }

  // WIDGET: KARTU VOUCHER
  Widget _buildVoucherTile(
      BuildContext context,
      Voucher v,
      Color text,
      Color sub,
      Color card,
      ) {
    final valid = v.isValid(subtotal);
    final isSelected = valid && v.code == selectedCode;
    final discount = v.calculateDiscount(subtotal);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: card,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isSelected ? Colors.blue : Colors.transparent,
          width: 2,
        ),
        boxShadow: isSelected
            ? [
          BoxShadow(
            color: Colors.blue.withValues(alpha: 0.15),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ]
            : const [],
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.all(12),
        enabled: valid,
        leading: Container(
          width: 50,
          height: 50,
          decoration: BoxDecoration(
            color: valid
                ? Colors.blue.withValues(alpha: 0.1)
                : Colors.grey.withValues(alpha: 0.2),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(
            Icons.local_offer,
            color: valid ? Colors.blue : Colors.grey,
          ),
        ),
        title: Text(
          v.code,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: valid ? text : Colors.grey,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 2),
            Text(
              v.description,
              style: TextStyle(color: sub, fontSize: 12),
            ),
            const SizedBox(height: 4),
            Text(
              valid
                  ? 'Hemat Rp ${NumberFormat('#,###', 'id_ID').format(discount)}'
                  : _invalidReason(v, subtotal),
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: valid ? Colors.green : Colors.red,
              ),
            ),
          ],
        ),
        trailing: isSelected
            ? const Icon(Icons.check_circle, color: Colors.blue)
            : null,
        onTap: valid ? () => Navigator.of(context).pop(v.code) : null,
      ),
    );
  }

  // HELPER: ALASAN TIDAK VALID
  String _invalidReason(Voucher v, int subtotal) {
    if (!v.isActive) return 'Voucher tidak aktif';
    if (DateTime.now().isAfter(v.validUntil)) return 'Sudah kadaluarsa';
    if (subtotal < v.minSpend) {
      return 'Min. belanja Rp ${NumberFormat('#,###', 'id_ID').format(v.minSpend)}';
    }
    return 'Tidak valid';
  }

  // WIDGET: EMPTY STATE
  Widget _buildEmptyState(Color text, Color sub) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.local_offer_outlined,
              size: 64,
              color: Colors.grey.shade400,
            ),
            const SizedBox(height: 16),
            Text(
              'Tidak ada voucher tersedia',
              style: TextStyle(
                color: text,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 6),
            Text(
              'Silakan cek kembali nanti atau hubungi admin.',
              style: TextStyle(color: sub, fontSize: 12),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}