import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/intl.dart';

import 'account.dart';
import 'session.dart';
import 'theme.dart';

part 'product.g.dart';

@HiveType(typeId: 0)
class Product extends HiveObject {
  @HiveField(0)
  String prodid;
  @HiveField(1)
  String name;
  @HiveField(2)
  String brand;
  @HiveField(3)
  int price;
  @HiveField(4)
  String desc;
  @HiveField(5)
  String img;
  @HiveField(6)
  int qty;
  @HiveField(7)
  int likes;
  @HiveField(8)
  bool liked;
  @HiveField(9)
  bool select;
  @HiveField(10)
  String category;
  @HiveField(11)
  int rating;
  @HiveField(12)
  String review;

  Product({
    required this.prodid,
    required this.name,
    required this.brand,
    required this.price,
    required this.desc,
    required this.img,
    this.qty = 0,
    this.likes = 0,
    this.liked = false,
    this.select = false,
    this.category = 'General',
    this.rating = 0,
    this.review = '',
  });
}

class CategoryButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;

  const CategoryButton({
    super.key,
    required this.label,
    required this.icon,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: appIsDarkMode,
      builder: (context, isDarkMode, child) {
        final Color activeBg = isDarkMode ? Colors.blue : Colors.white;
        final Color inactiveBg = isDarkMode
            ? const Color.fromARGB(255, 30, 40, 50)
            : Colors.white;
        final Color activeFg = isDarkMode ? Colors.white : Colors.blue;
        final Color inactiveFg = isDarkMode ? Colors.white : Colors.black;
        return GestureDetector(
          onTap: onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: 75,
            height: 75,
            margin: const EdgeInsets.only(right: 10),
            decoration: BoxDecoration(
              color: isSelected ? activeBg : inactiveBg,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isSelected
                    ? (isDarkMode ? Colors.white : Colors.blue)
                    : Colors.transparent,
                width: 2,
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  icon,
                  size: 26,
                  color: isSelected ? activeFg : inactiveFg,
                ),
                const SizedBox(height: 6),
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight:
                    isSelected ? FontWeight.bold : FontWeight.normal,
                    color: isSelected ? activeFg : inactiveFg,
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class ResponsiveProductList extends StatelessWidget {
  final List<Product> productList;
  final double imageSize;
  final Function(Product, int) onProductTap;
  final Function(Product, int) onProductDoubleTap;
  final Function(Product, int) onProductLongPress;

  const ResponsiveProductList({
    super.key,
    required this.productList,
    required this.imageSize,
    required this.onProductTap,
    required this.onProductDoubleTap,
    required this.onProductLongPress,
  });

  int _calculateColumns(double screenWidth) {
    if (screenWidth >= 1450) return 4;
    if (screenWidth >= 1100) return 3;
    return 2;
  }

  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.of(context).size.width;

    if (screenWidth < 700) {
      return ListView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: productList.length,
        itemBuilder: (context, index) {
          final product = productList[index];
          return ProductCard(
            product: product,
            imageSize: imageSize,
            onTap: () => onProductTap(product, index),
            onDoubleTap: () => onProductDoubleTap(product, index),
            onLongPress: () => onProductLongPress(product, index),
          );
        },
      );
    }

    final int columns = _calculateColumns(screenWidth);

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: productList.length,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: columns,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 0.75,
      ),
      itemBuilder: (context, index) {
        final product = productList[index];

        return ProductCard(
          product: product,
          imageSize: imageSize,
          onTap: () => onProductTap(product, index),
          onDoubleTap: () => onProductDoubleTap(product, index),
          onLongPress: () => onProductLongPress(product, index),
        );
      },
    );
  }
}

class ProductCard extends StatefulWidget {
  final Product product;
  final double imageSize;
  final VoidCallback onTap;
  final VoidCallback onDoubleTap;
  final VoidCallback onLongPress;

  const ProductCard({
    super.key,
    required this.product,
    required this.imageSize,
    required this.onTap,
    required this.onDoubleTap,
    required this.onLongPress,
  });

  @override
  State<ProductCard> createState() => _ProductCardState();
}

class _ProductCardState extends State<ProductCard> {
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

  @override
  Widget build(BuildContext context) {
    final bool isGrid = MediaQuery.of(context).size.width >= 700;

    return ValueListenableBuilder<bool>(
      valueListenable: appIsDarkMode,
      builder: (context, isDarkMode, child) {
        final Color cardBg = isDarkMode
            ? const Color.fromARGB(255, 30, 40, 50)
            : Colors.white;
        final Color textColor = isDarkMode ? Colors.white : Colors.black;
        final Color subTextColor = isDarkMode ? Colors.white70 : Colors.black54;

        return GestureDetector(
          onTap: widget.onTap,
          onDoubleTap: widget.onDoubleTap,
          onLongPress: widget.onLongPress,
          child: Container(
            margin: EdgeInsets.only(bottom: isGrid ? 0 : 10),
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: cardBg,
              borderRadius: BorderRadius.circular(12),
              boxShadow: const [
                BoxShadow(
                  color: Colors.black12,
                  blurRadius: 5,
                  offset: Offset(0, 2),
                ),
              ],
            ),
            child: isGrid
                ? _buildGridProductContent(textColor, subTextColor)
                : _buildListProductContent(textColor, subTextColor),
          ),
        );
      },
    );
  }

  Widget _buildSquareImage({required Color placeholderColor}) {
    return AspectRatio(
      aspectRatio: 1.0,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.grey.shade200,
          borderRadius: BorderRadius.circular(8),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: Image.asset(
            widget.product.img,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => Center(
              child: Icon(
                Icons.image,
                size: 40,
                color: placeholderColor,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLikeButton({
    required Color textColor,
    required Color subTextColor,
    required double textSize,
    required double iconSize,
  }) {
    return ValueListenableBuilder<Box<Account>>(
      valueListenable: Hive.box<Account>('accounts').listenable(),
      builder: (context, box, _) {
        final account = box.get(currentAccountKey.value);
        final isLiked = account?.wishlistProductIds.contains(widget.product.prodid) ?? false;
        final likeCount = isLiked ? 1 : 0;

        return InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: _toggleLike,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Text(
                  '$likeCount',
                  style: TextStyle(fontSize: textSize, color: textColor),
                ),
                const SizedBox(width: 5),
                Icon(
                  isLiked ? Icons.favorite : Icons.favorite_border,
                  color: isLiked ? Colors.red : subTextColor,
                  size: iconSize,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildGridProductContent(Color textColor, Color subTextColor) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSquareImage(placeholderColor: subTextColor),
        const SizedBox(height: 8),
        Text(
          widget.product.name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 16,
            color: textColor,
          ),
        ),
        Text(
          widget.product.brand,
          style: TextStyle(color: subTextColor, fontSize: 12),
        ),
        const Spacer(),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Rp. ${NumberFormat('#,###').format(widget.product.price)}',
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.blue,
                fontSize: 25,
              ),
            ),
            _buildLikeButton(
              textColor: textColor,
              subTextColor: subTextColor,
              textSize: 20,
              iconSize: 25,
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildListProductContent(Color textColor, Color subTextColor) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        SizedBox(
          width: widget.imageSize,
          height: widget.imageSize,
          child: _buildSquareImage(placeholderColor: subTextColor),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                widget.product.name,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                  color: textColor,
                ),
              ),
              Text(
                widget.product.brand,
                style: TextStyle(color: subTextColor, fontSize: 12),
              ),
              Text(
                widget.product.desc,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 12, color: subTextColor),
              ),
              const SizedBox(height: 5),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Rp. ${NumberFormat('#,###').format(widget.product.price)}',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.blue,
                      fontSize: 20,
                    ),
                  ),
                  _buildLikeButton(
                    textColor: textColor,
                    subTextColor: subTextColor,
                    textSize: 15,
                    iconSize: 20,
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}