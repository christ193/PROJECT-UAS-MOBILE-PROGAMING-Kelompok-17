import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'component/theme.dart';
import 'component/account.dart';
import 'component/session.dart';
import 'component/product.dart';
import 'productdetail.dart';

class WishlistPage extends StatelessWidget {
  final VoidCallback? onExplorePressed;

  const WishlistPage({super.key, this.onExplorePressed});

  // BUILD
  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: appIsDarkMode,
      builder: (context, isDarkMode, child) {

        // Warna tema
        final backgroundColor = isDarkMode ? const Color.fromARGB(255, 20, 28, 36) : const Color(0xFFF5F7FA);
        final cardColor = isDarkMode ? const Color.fromARGB(255, 30, 40, 50) : Colors.white;
        final textColor = isDarkMode ? Colors.white : Colors.black87;
        final subTextColor = isDarkMode ? Colors.white70 : Colors.black54;

        return Scaffold(
          backgroundColor: backgroundColor,
          body: ValueListenableBuilder<Box<Account>>(
            valueListenable: Hive.box<Account>('accounts').listenable(),
            builder: (context, accountBox, _) {
              // Ambil akun aktif & wishlist-nya
              final account = accountBox.get(currentAccountKey.value);
              final userWishlistIds = account?.wishlistProductIds ?? [];

              return ValueListenableBuilder<Box<Product>>(
                valueListenable: Hive.box<Product>('products').listenable(),
                builder: (context, box, _) {

                  // Filter produk yang ada di wishlist
                  final wishlistItems = box.values
                      .where((item) => userWishlistIds.contains(item.prodid))
                      .toList();

                  return Column(
                    children: [
                      _buildHeader(textColor, subTextColor),
                      Expanded(
                        child: wishlistItems.isEmpty
                            ? _buildEmptyState(
                            cardColor, textColor, subTextColor)
                            : _buildWishlistList(context, wishlistItems),
                      ),
                    ],
                  );
                },
              );
            },
          ),
        );
      },
    );
  }

  // WIDGET: HEADER
  Widget _buildHeader(Color textColor, Color subTextColor) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Produk Wishlist',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: textColor,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            'Daftar produk favorit pilihanmu',
            style: TextStyle(fontSize: 12, color: subTextColor),
          ),
        ],
      ),
    );
  }

  // WIDGET: EMPTY STATE
  Widget _buildEmptyState(
      Color cardColor, Color textColor, Color subTextColor) {
    return Padding(
      padding:
      const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: Container(
        width: double.infinity,
        height: 260,
        decoration: BoxDecoration(
          color: cardColor,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.favorite_border,
                size: 64, color: Colors.grey.shade400),
            const SizedBox(height: 16),
            Text(
              'Wishlist masih kosong',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: textColor,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Sukai produk favoritmu untuk menyimpannya di sini',
              style: TextStyle(fontSize: 12, color: subTextColor),
            ),
            const SizedBox(height: 18),
            SizedBox(
              height: 38,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF2196F3),
                  foregroundColor: Colors.white,
                  elevation: 0,
                  padding:
                  const EdgeInsets.symmetric(horizontal: 24),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                onPressed: onExplorePressed,
                child: const Text(
                  'Cari Produk',
                  style: TextStyle(
                      fontSize: 13, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // WIDGET: LIST WISHLIST
  Widget _buildWishlistList(
      BuildContext context, List<Product> wishlistItems) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: ResponsiveProductList(
        productList: wishlistItems,
        imageSize: 80,
        onProductTap: (product, index) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => ProductDetail(product: product),
            ),
          );
        },
        onProductDoubleTap: (product, index) {
          product.select = !product.select;
          product.save();
        },
        onProductLongPress: (product, index) {
          product.qty++;
          product.save();
        },
      ),
    );
  }
}