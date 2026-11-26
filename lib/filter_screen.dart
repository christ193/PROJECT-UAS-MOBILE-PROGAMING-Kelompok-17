import 'package:flutter/material.dart';
import 'component/theme.dart';

class FilterScreen extends StatefulWidget {
  const FilterScreen({super.key});

  @override
  State<FilterScreen> createState() => _FilterScreenState();
}

class _FilterScreenState extends State<FilterScreen> {
  // STATE CHECKBOX (KATEGORI)
  bool showHeadset = true;
  bool showMouse = true;
  bool showKeyboard = true;
  bool showAccessories = true;

  // STATE TOGGLE (PREFERENSI)
  bool onlyInStock = false;
  bool onlyDiscounted = false;

  // STATE SPINNER (URUTAN)
  String sortBy = 'Termurah';
  final List<String> sortOptions = [
    'Termurah',
    'Termahal',
    'Nama A-Z',
    'Rating Tertinggi',
  ];

  // HANDLER TERAPKAN FILTER
  void _applyFilter() {
    Navigator.pop(context, {
      'categories': {
        'Headset': showHeadset,
        'Mouse': showMouse,
        'Keyboard': showKeyboard,
        'Accessories': showAccessories,
      },
      'onlyInStock': onlyInStock,
      'onlyDiscounted': onlyDiscounted,
      'sortBy': sortBy,
    });
  }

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

        return Scaffold(
          backgroundColor: bg,
          appBar: AppBar(title: const Text('Filter Produk')),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _buildCategorySection(card, text),
              const SizedBox(height: 16),
              _buildPreferenceSection(card, text),
              const SizedBox(height: 16),
              _buildSortSection(card, text),
              const SizedBox(height: 24),
              _buildApplyButton(),
            ],
          ),
        );
      },
    );
  }

  // WIDGET: CHECKBOX KATEGORI
  Widget _buildCategorySection(Color card, Color text) {
    return Container(
      decoration: BoxDecoration(
        color: card,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionTitle('Kategori', text),
          CheckboxListTile(
            value: showHeadset,
            onChanged: (v) => setState(() => showHeadset = v ?? false),
            title: Text('Headset', style: TextStyle(color: text)),
            controlAffinity: ListTileControlAffinity.leading,
          ),
          CheckboxListTile(
            value: showMouse,
            onChanged: (v) => setState(() => showMouse = v ?? false),
            title: Text('Mouse', style: TextStyle(color: text)),
            controlAffinity: ListTileControlAffinity.leading,
          ),
          CheckboxListTile(
            value: showKeyboard,
            onChanged: (v) => setState(() => showKeyboard = v ?? false),
            title: Text('Keyboard', style: TextStyle(color: text)),
            controlAffinity: ListTileControlAffinity.leading,
          ),
          CheckboxListTile(
            value: showAccessories,
            onChanged: (v) => setState(() => showAccessories = v ?? false),
            title: Text('Accessories', style: TextStyle(color: text)),
            controlAffinity: ListTileControlAffinity.leading,
          ),
        ],
      ),
    );
  }

  // WIDGET: TOGGLE PREFERENSI
  Widget _buildPreferenceSection(Color card, Color text) {
    return Container(
      decoration: BoxDecoration(
        color: card,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionTitle('Preferensi', text),
          SwitchListTile(
            value: onlyInStock,
            onChanged: (v) => setState(() => onlyInStock = v),
            title: Text('Hanya stok tersedia',
                style: TextStyle(color: text)),
            secondary: const Icon(Icons.inventory_2_outlined),
          ),
          SwitchListTile(
            value: onlyDiscounted,
            onChanged: (v) => setState(() => onlyDiscounted = v),
            title: Text('Hanya produk diskon',
                style: TextStyle(color: text)),
            secondary: const Icon(Icons.local_offer_outlined),
          ),
        ],
      ),
    );
  }

  // WIDGET: SPINNER URUTAN
  Widget _buildSortSection(Color card, Color text) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: card,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Urutkan Berdasarkan',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: text,
            ),
          ),
          const SizedBox(height: 10),
          DropdownButtonFormField<String>(
            value: sortBy,
            decoration: InputDecoration(
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 8,
              ),
            ),
            items: sortOptions
                .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                .toList(),
            onChanged: (v) {
              if (v != null) setState(() => sortBy = v);
            },
          ),
        ],
      ),
    );
  }

  // WIDGET: TOMBOL TERAPKAN
  Widget _buildApplyButton() {
    return SizedBox(
      height: 50,
      width: double.infinity,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF2196F3),
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
        onPressed: _applyFilter,
        child: const Text(
          'Terapkan Filter',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }

  // WIDGET: JUDUL SECTION
  Widget _sectionTitle(String title, Color text) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      child: Text(
        title,
        style: TextStyle(fontWeight: FontWeight.bold, color: text),
      ),
    );
  }
}