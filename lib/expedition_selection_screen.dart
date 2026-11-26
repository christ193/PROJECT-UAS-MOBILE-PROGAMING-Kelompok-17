import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/intl.dart';

import 'component/expedition.dart';
import 'component/theme.dart';

class ExpeditionSelectionScreen extends StatelessWidget {
  final String? selectedId;

  const ExpeditionSelectionScreen({super.key, this.selectedId});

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
            title: const Text('Pilih Ekspedisi'),
            actions: [
              IconButton(
                tooltip: 'Info ekspedisi',
                icon: const Icon(Icons.info_outline),
                onPressed: () => _showInfoDialog(context, text, sub),
              ),
            ],
          ),
          body: SafeArea(
            child: ValueListenableBuilder<Box<Expedition>>(
              valueListenable:
              Hive.box<Expedition>('expeditions').listenable(),
              builder: (context, box, _) {
                final list = box.values.toList();

                if (list.isEmpty) {
                  return _buildEmptyState(text, sub);
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: list.length,
                  itemBuilder: (context, i) {
                    final exp = list[i];
                    return _buildExpeditionTile(
                        context, exp, text, sub, card);
                  },
                );
              },
            ),
          ),
        );
      },
    );
  }

  // WIDGET: KARTU EKSPEDISI
  Widget _buildExpeditionTile(
      BuildContext context,
      Expedition exp,
      Color text,
      Color sub,
      Color card,
      ) {
    final isSelected = exp.id == selectedId;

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
        contentPadding: const EdgeInsets.all(14),
        leading: Container(
          width: 50,
          height: 50,
          decoration: BoxDecoration(
            color: isSelected
                ? Colors.blue.withValues(alpha: 0.15)
                : Colors.blue.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(
            Icons.local_shipping,
            color: isSelected ? Colors.blue.shade700 : Colors.blue,
          ),
        ),
        title: Text(
          '${exp.name} - ${exp.service}',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: text,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Text(
          'Estimasi: ${exp.etd}',
          style: TextStyle(fontSize: 12, color: sub),
        ),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              'Rp ${NumberFormat('#,###', 'id_ID').format(exp.cost)}',
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: Color(0xFF2196F3),
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 4),
            _buildTrailingBadge(isSelected),
          ],
        ),
        onTap: () => Navigator.of(context).pop(exp.id),
      ),
    );
  }

  // WIDGET: BADGE TRAILING
  Widget _buildTrailingBadge(bool isSelected) {
    if (isSelected) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        decoration: BoxDecoration(
          color: Colors.blue,
          borderRadius: BorderRadius.circular(4),
        ),
        child: const Text(
          'Dipilih',
          style: TextStyle(
            color: Colors.white,
            fontSize: 9,
            fontWeight: FontWeight.bold,
          ),
        ),
      );
    }
    return const Icon(
      Icons.check_circle_outline,
      color: Colors.grey,
      size: 18,
    );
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
              Icons.local_shipping_outlined,
              size: 64,
              color: Colors.grey.shade400,
            ),
            const SizedBox(height: 16),
            Text(
              'Tidak ada ekspedisi tersedia',
              style: TextStyle(
                color: text,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 6),
            Text(
              'Silakan hubungi admin atau coba lagi nanti.',
              style: TextStyle(color: sub, fontSize: 12),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  // DIALOG: INFO
  void _showInfoDialog(BuildContext context, Color text, Color sub) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
          'Tentang Ekspedisi',
          style: TextStyle(
            color: text,
            fontWeight: FontWeight.bold,
          ),
        ),
        content: Text(
          'Pilih jasa pengiriman sesuai kebutuhan Anda. '
              'Ongkos kirim akan ditambahkan ke total pembayaran saat checkout.\n\n'
              'Estimasi waktu pengiriman dapat berubah tergantung lokasi tujuan.',
          style: TextStyle(fontSize: 13, color: sub),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Mengerti'),
          ),
        ],
      ),
    );
  }
}