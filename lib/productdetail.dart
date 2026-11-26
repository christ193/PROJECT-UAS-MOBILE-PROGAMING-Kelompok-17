import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/intl.dart';

import 'component/account.dart';
import 'component/product.dart';
import 'component/session.dart';
import 'component/theme.dart';

class ProductDetail extends StatefulWidget {
  final Product product;
  final VoidCallback? onNavigateToCart;

  const ProductDetail({
    super.key,
    required this.product,
    this.onNavigateToCart,
  });

  @override
  State<ProductDetail> createState() => _ProductDetailState();
}

class _ProductDetailState extends State<ProductDetail> {
  // STATE JUMLAH
  int quantity = 1;

  // HANDLER LIKE
  void _toggleLike() {
    final box = Hive.box<Account>('accounts');
    final account = box.get(currentAccountKey.value);
    if (account == null) return;

    setState(() {
      if (account.wishlistProductIds.contains(widget.product.prodid)) {
        account.wishlistProductIds.remove(widget.product.prodid);
      } else {
        account.wishlistProductIds.add(widget.product.prodid);
      }
      account.save();
    });
  }

  // HANDLER TAMBAH KERANJANG
  void _addToCart() {
    widget.product.qty += quantity;
    widget.product.save();
    Navigator.pop(context);
    if (widget.onNavigateToCart != null) {
      widget.onNavigateToCart!();
    }
  }

  // BUILD
  @override
  Widget build(BuildContext context) {
    final int subtotal = widget.product.price * quantity;

    return ValueListenableBuilder<bool>(
      valueListenable: appIsDarkMode,
      builder: (context, isDarkMode, child) {
        final bg = isDarkMode
            ? const Color.fromARGB(255, 30, 40, 50)
            : const Color(0xFFF5F7FA);
        final textColor = isDarkMode ? Colors.white : Colors.black87;
        final subTextColor = isDarkMode ? Colors.white70 : Colors.black54;

        final account =
        Hive.box<Account>('accounts').get(currentAccountKey.value);
        final isLiked = account?.wishlistProductIds
            .contains(widget.product.prodid) ??
            false;

        return Scaffold(
          backgroundColor: bg,
          appBar: AppBar(
            backgroundColor: const Color(0xFF2196F3),
            foregroundColor: Colors.white,
            elevation: 0,
            title: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Detail Produk',
                    style: TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 20)),
                Text('Pilih menu sesuai kebutuhan',
                    style: TextStyle(
                        fontSize: 12, fontWeight: FontWeight.normal)),
              ],
            ),
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildProductImage(isDarkMode),
                const SizedBox(height: 16),
                _buildProductTitle(textColor, subTextColor),
                const SizedBox(height: 12),
                _buildLikeAndCategory(isLiked, textColor, subTextColor),
                const SizedBox(height: 16),
                _buildPrice(),
                const SizedBox(height: 16),
                _buildDescription(textColor, subTextColor, isDarkMode),
                const SizedBox(height: 20),
                _buildQuantitySelector(textColor, isDarkMode),
                const SizedBox(height: 20),
                _buildSubtotal(subtotal),
                const SizedBox(height: 16),
                _buildAddToCartButton(),
              ],
            ),
          ),
        );
      },
    );
  }

  // WIDGET: GAMBAR PRODUK
  Widget _buildProductImage(bool isDarkMode) {
    return Container(
      width: double.infinity,
      height: 220,
      decoration: BoxDecoration(
        color: isDarkMode
            ? const Color.fromARGB(255, 45, 55, 65)
            : Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Image.asset(
          widget.product.img,
          fit: BoxFit.contain,
          errorBuilder: (_, __, ___) => const Center(
            child: Icon(Icons.headphones,
                size: 100, color: Color(0xFF5A7380)),
          ),
        ),
      ),
    );
  }

  // WIDGET: NAMA & BRAND
  Widget _buildProductTitle(Color textColor, Color subTextColor) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.product.name,
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: textColor,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          widget.product.brand.toUpperCase(),
          style: TextStyle(fontSize: 14, color: subTextColor),
        ),
      ],
    );
  }

  // WIDGET: LIKE + KATEGORI
  Widget _buildLikeAndCategory(
      bool isLiked, Color textColor, Color subTextColor) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: _toggleLike,
          child: Row(
            children: [
              Icon(
                isLiked ? Icons.favorite : Icons.favorite_border,
                color: isLiked ? Colors.red : subTextColor,
                size: 22,
              ),
              const SizedBox(width: 6),
              Text(
                '${isLiked ? 1 : 0} Like',
                style: TextStyle(fontSize: 14, color: textColor),
              ),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          decoration: BoxDecoration(
            color: const Color(0xFFE1F5FE),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            widget.product.category.isNotEmpty
                ? widget.product.category
                : 'Audio',
            style: const TextStyle(
              color: Color(0xFF0288D1),
              fontWeight: FontWeight.bold,
              fontSize: 12,
            ),
          ),
        ),
      ],
    );
  }

  // WIDGET: HARGA
  Widget _buildPrice() {
    return Text(
      'Rp ${NumberFormat('#,###', 'id_ID').format(widget.product.price)}',
      style: const TextStyle(
        fontSize: 26,
        fontWeight: FontWeight.bold,
        color: Color(0xFF2196F3),
      ),
    );
  }

  // WIDGET: DESKRIPSI
  Widget _buildDescription(
      Color textColor, Color subTextColor, bool isDarkMode) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Deskripsi Produk',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: textColor,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: isDarkMode
                ? const Color.fromARGB(255, 45, 55, 65)
                : Colors.white,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            widget.product.desc,
            style: TextStyle(
              fontSize: 14,
              color: subTextColor,
              height: 1.5,
            ),
          ),
        ),
      ],
    );
  }

  // WIDGET: PEMILIH JUMLAH
  Widget _buildQuantitySelector(Color textColor, bool isDarkMode) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Jumlah Produk',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: textColor,
          ),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            _qtyButton(
              bgColor:
              isDarkMode ? Colors.grey.shade800 : Colors.grey.shade200,
              icon: Icons.remove,
              iconColor: Colors.grey.shade800,
              onTap: () {
                if (quantity > 1) setState(() => quantity--);
              },
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                '$quantity',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: textColor,
                ),
              ),
            ),
            _qtyButton(
              bgColor: const Color(0xFF2196F3),
              icon: Icons.add,
              iconColor: Colors.white,
              onTap: () => setState(() => quantity++),
            ),
          ],
        ),
      ],
    );
  }

  Widget _qtyButton({
    required Color bgColor,
    required IconData icon,
    required Color iconColor,
    required VoidCallback onTap,
  }) {
    return Container(
      width: 36,
      height: 36,
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(8),
      ),
      child: IconButton(
        padding: EdgeInsets.zero,
        icon: Icon(icon, size: 18, color: iconColor),
        onPressed: onTap,
      ),
    );
  }

  // WIDGET: SUBTOTAL
  Widget _buildSubtotal(int subtotal) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: const Color(0xFFE1F5FE),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Text(
            'Subtotal',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          Text(
            'Rp ${NumberFormat('#,###', 'id_ID').format(subtotal)}',
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Color(0xFF0288D1),
            ),
          ),
        ],
      ),
    );
  }

  // WIDGET: TOMBOL TAMBAH
  Widget _buildAddToCartButton() {
    return SizedBox(
      width: double.infinity,
      height: 50,
      child: ElevatedButton.icon(
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF2196F3),
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
        icon: const Icon(Icons.shopping_cart_outlined),
        label: const Text(
          'Tambah ke Keranjang',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        onPressed: _addToCart,
      ),
    );
  }
}