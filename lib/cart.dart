import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/intl.dart';

import 'component/theme.dart';
import '../component/product.dart';
import '../component/account.dart';
import '../component/session.dart';
import '../productdetail.dart';
import 'checkout.dart';

class CartPage extends StatelessWidget {
  final VoidCallback? onShopNowPressed;

  const CartPage({super.key, this.onShopNowPressed});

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
          body: ValueListenableBuilder<Box<Product>>(
            valueListenable: Hive.box<Product>('products').listenable(),
            builder: (context, box, _) {
              final cartItems =
              box.values.where((item) => item.qty > 0).toList();

              int totalQuantity = 0;
              int totalPrice = 0;
              for (var item in cartItems) {
                totalQuantity += item.qty;
                totalPrice += (item.price * item.qty);
              }

              return Column(
                children: [
                  _buildHeader(textColor, subTextColor),
                  Expanded(
                    child: cartItems.isEmpty
                        ? _buildEmptyState(
                        cardColor, textColor, subTextColor)
                        : _buildCartList(context, cartItems),
                  ),
                  _buildCheckoutBar(
                      context, totalQuantity, totalPrice, cardColor,
                      textColor, subTextColor, cartItems),
                ],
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
            'Produk di Keranjang',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: textColor,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            'Produk dengan jumlah lebih dari 0',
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
            Icon(Icons.shopping_cart_outlined,
                size: 64, color: Colors.grey.shade400),
            const SizedBox(height: 16),
            Text(
              'Keranjang masih kosong',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: textColor,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Tambahkan produk dengan tombol +',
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
                onPressed: onShopNowPressed,
                child: const Text(
                  'Belanja Sekarang',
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

  // WIDGET: LIST KERANJANG
  Widget _buildCartList(BuildContext context, List<Product> cartItems) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: cartItems.length,
      itemBuilder: (context, index) {
        final product = cartItems[index];
        return CartItemCard(
          product: product,
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => ProductDetail(product: product),
              ),
            );
          },
        );
      },
    );
  }

  // WIDGET: BOTTOM CHECKOUT BAR
  Widget _buildCheckoutBar(
      BuildContext context,
      int totalQuantity,
      int totalPrice,
      Color cardColor,
      Color textColor,
      Color subTextColor,
      List<Product> cartItems,
      ) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: cardColor,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, -3),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Total ($totalQuantity produk)',
                style: TextStyle(fontSize: 12, color: subTextColor),
              ),
              const SizedBox(height: 2),
              Text(
                'Rp ${NumberFormat('#,###', 'id_ID').format(totalPrice)}',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF2196F3),
                ),
              ),
            ],
          ),
          SizedBox(
            height: 44,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: cartItems.isNotEmpty
                    ? const Color(0xFF2196F3)
                    : Colors.grey.shade400,
                foregroundColor: Colors.white,
                elevation: 0,
                padding: const EdgeInsets.symmetric(horizontal: 28),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              onPressed: cartItems.isNotEmpty
                  ? () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => CheckoutScreen(
                      onShopNowPressed: onShopNowPressed,
                    ),
                  ),
                );
              }
                  : null,
              child: const Text(
                'Checkout',
                style: TextStyle(
                    fontSize: 14, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// CART ITEM CARD
class CartItemCard extends StatefulWidget {
  final Product product;
  final VoidCallback onTap;

  const CartItemCard({
    super.key,
    required this.product,
    required this.onTap,
  });

  @override
  State<CartItemCard> createState() => _CartItemCardState();
}

class _CartItemCardState extends State<CartItemCard> {

  // BUILD
  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: appIsDarkMode,
      builder: (context, isDarkMode, child) {
        final cardColor = isDarkMode
            ? const Color.fromARGB(255, 30, 40, 50)
            : Colors.white;
        final imageBgColor = isDarkMode
            ? const Color.fromARGB(255, 45, 55, 65)
            : const Color(0xFFF0F4F8);
        final textColor = isDarkMode ? Colors.white : Colors.black87;
        final subTextColor =
        isDarkMode ? Colors.white70 : Colors.black45;

        return GestureDetector(
          onTap: widget.onTap,
          child: Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: cardColor,
              borderRadius: BorderRadius.circular(16),
              boxShadow: const [
                BoxShadow(
                  color: Colors.black12,
                  blurRadius: 4,
                  offset: Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildProductImage(imageBgColor),
                const SizedBox(width: 14),
                Expanded(
                  child: SizedBox(
                    height: 85,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _buildProductInfo(textColor, subTextColor),
                        _buildActionRow(subTextColor, textColor),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // WIDGET: GAMBAR PRODUK
  Widget _buildProductImage(Color imageBgColor) {
    return Container(
      width: 85,
      height: 85,
      decoration: BoxDecoration(
        color: imageBgColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Image.asset(
          widget.product.img,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => Center(
            child: Icon(
              Icons.headphones,
              size: 48,
              color: Colors.blueGrey.shade400,
            ),
          ),
        ),
      ),
    );
  }

  // WIDGET: INFO PRODUK
  Widget _buildProductInfo(Color textColor, Color subTextColor) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.product.name,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 15,
            color: textColor,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 2),
        Text(
          widget.product.brand.toUpperCase(),
          style: TextStyle(fontSize: 12, color: subTextColor),
        ),
        const SizedBox(height: 2),
        Text(
          'Rp ${NumberFormat('#,###', 'id_ID').format(widget.product.price)}',
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 15,
            color: Color(0xFF2196F3),
          ),
        ),
      ],
    );
  }

  // WIDGET: LIKE + QTY CONTROL
  Widget _buildActionRow(Color subTextColor, Color textColor) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        _buildLikeButton(subTextColor),
        _buildQtyControl(textColor),
      ],
    );
  }

  Widget _buildLikeButton(Color subTextColor) {
    return ValueListenableBuilder<Box<Account>>(
      valueListenable: Hive.box<Account>('accounts').listenable(),
      builder: (context, box, _) {
        final account = box.get(currentAccountKey.value);
        final isLiked = account?.wishlistProductIds
            .contains(widget.product.prodid) ??
            false;
        final likeCount = isLiked ? 1 : 0;

        return InkWell(
          onTap: () {
            if (account != null) {
              setState(() {
                if (isLiked) {
                  account.wishlistProductIds.remove(widget.product.prodid);
                } else {
                  account.wishlistProductIds.add(widget.product.prodid);
                }
                account.save();
              });
            }
          },
          borderRadius: BorderRadius.circular(12),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                isLiked ? Icons.favorite : Icons.favorite_border,
                size: 18,
                color: isLiked ? Colors.red : subTextColor,
              ),
              const SizedBox(width: 4),
              Text(
                '$likeCount',
                style: TextStyle(fontSize: 13, color: subTextColor),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildQtyControl(Color textColor) {
    return Row(
      children: [
        _qtyBtn(
          bgColor: const Color(0xFFEBF3FA),
          icon: Icons.remove,
          iconColor: Colors.blueGrey,
          onTap: () {
            widget.product.qty--;
            widget.product.save();
          },
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 7.5),
          child: Text(
            '${widget.product.qty}',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: textColor,
            ),
          ),
        ),
        _qtyBtn(
          bgColor: const Color(0xFF2196F3),
          icon: Icons.add,
          iconColor: Colors.white,
          onTap: () {
            widget.product.qty++;
            widget.product.save();
          },
        ),
      ],
    );
  }

  Widget _qtyBtn({
    required Color bgColor,
    required IconData icon,
    required Color iconColor,
    required VoidCallback onTap,
  }) {
    return Container(
      width: 20,
      height: 20,
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(8),
      ),
      child: IconButton(
        padding: EdgeInsets.zero,
        icon: Icon(icon, size: 15, color: iconColor),
        onPressed: onTap,
      ),
    );
  }
}