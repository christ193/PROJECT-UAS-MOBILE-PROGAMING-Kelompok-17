import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'component/product.dart';
import 'productdetail.dart';
import 'filter_screen.dart';

class HomePage extends StatefulWidget {
  final Function(int)? onSelectTab;

  const HomePage({super.key, this.onSelectTab});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  // STATE KATEGORI
  String selectedCategory = 'All';

  // STATE HASIL FILTER
  Map<String, bool> categoryFilter = {
    'Headset': true,
    'Mouse': true,
    'Keyboard': true,
    'Accessories': true,
  };
  bool onlyInStock = false;
  bool onlyDiscounted = false;
  String sortBy = 'Termurah';

  // DATA KATEGORI
  final List<Map<String, dynamic>> categories = [
    {'label': 'All', 'icon': Icons.apps},
    {'label': 'Headset', 'icon': Icons.headphones},
    {'label': 'Mouse', 'icon': Icons.mouse},
    {'label': 'Keyboard', 'icon': Icons.keyboard},
    {'label': 'Accessories', 'icon': Icons.extension},
  ];

  // HANDLER BUKA FILTER
  Future<void> _openFilter() async {
    final result = await Navigator.push<Map<String, dynamic>>(
      context,
      MaterialPageRoute(builder: (_) => const FilterScreen()),
    );
    if (result != null && mounted) {
      setState(() {
        categoryFilter =
        Map<String, bool>.from(result['categories'] as Map);
        onlyInStock = result['onlyInStock'] as bool;
        onlyDiscounted = result['onlyDiscounted'] as bool;
        sortBy = result['sortBy'] as String;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Filter diterapkan: urut $sortBy'),
          backgroundColor: Colors.green,
        ),
      );
    }
  }

  // LOGIKA FILTER & SORT
  List<Product> _applyFilterAndSort(Iterable<Product> products) {
    final filtered = products.where((product) {
      if (selectedCategory != 'All' &&
          product.category.toLowerCase() !=
              selectedCategory.toLowerCase()) {
        return false;
      }
      final catKey = product.category;
      if (categoryFilter.containsKey(catKey) &&
          categoryFilter[catKey] == false) {
        return false;
      }
      return true;
    }).toList();

    switch (sortBy) {
      case 'Termurah':
        filtered.sort((a, b) => a.price.compareTo(b.price));
        break;
      case 'Termahal':
        filtered.sort((a, b) => b.price.compareTo(a.price));
        break;
      case 'Nama A-Z':
        filtered.sort(
                (a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
        break;
      case 'Rating Tertinggi':
        filtered.sort((a, b) => b.rating.compareTo(a.rating));
        break;
    }
    return filtered;
  }

  // BUILD
  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildBanner(),
          const SizedBox(height: 15),
          _buildCategoryHeader(),
          const SizedBox(height: 10),
          _buildCategoryBar(),
          const SizedBox(height: 15),
          const Text(
            'Produk kami',
            style: TextStyle(fontSize: 25, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          _buildProductList(),
        ],
      ),
    );
  }

  // WIDGET: BANNER
  Widget _buildBanner() {
    return Container(
      width: double.infinity,
      height: 150,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.blue.shade700, Colors.blue.shade400],
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Stack(
        children: [
          Positioned(
            right: -20,
            bottom: -20,
            child: Container(
              width: 130,
              height: 130,
              decoration: const BoxDecoration(
                color: Colors.white24,
                shape: BoxShape.circle,
              ),
            ),
          ),
          const Padding(
            padding: EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'BELANJA MUDAH DAN MURAH',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 5),
                Text(
                  'Temukan produk favorit-mu',
                  style: TextStyle(color: Colors.white, fontSize: 13),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // WIDGET: HEADER KATEGORI
  Widget _buildCategoryHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        const Text(
          'Kategori',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        IconButton(
          tooltip: 'Filter produk',
          icon: const Icon(Icons.tune),
          onPressed: _openFilter,
        ),
      ],
    );
  }

  // WIDGET: BAR KATEGORI
  Widget _buildCategoryBar() {
    return SizedBox(
      height: 80,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: categories.length,
        itemBuilder: (context, index) {
          final cat = categories[index];
          final label = cat['label'] as String;
          final icon = cat['icon'] as IconData;
          return CategoryButton(
            label: label,
            icon: icon,
            isSelected: selectedCategory == label,
            onTap: () => setState(() => selectedCategory = label),
          );
        },
      ),
    );
  }

  // WIDGET: DAFTAR PRODUK
  Widget _buildProductList() {
    return ValueListenableBuilder<Box<Product>>(
      valueListenable: Hive.box<Product>('products').listenable(),
      builder: (context, box, _) {
        final products = _applyFilterAndSort(box.values);

        if (products.isEmpty) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(20.0),
              child: Text('Tidak ada produk untuk kategori ini.'),
            ),
          );
        }

        return ResponsiveProductList(
          productList: products,
          imageSize: 80,
          onProductTap: (product, index) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => ProductDetail(
                  product: product,
                  onNavigateToCart: () {
                    if (widget.onSelectTab != null) {
                      widget.onSelectTab!(1);
                    }
                  },
                ),
              ),
            );
          },
          onProductDoubleTap: (product, index) {},
          onProductLongPress: (product, index) {
            product.qty++;
            product.save();
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  'Increased qty for ${product.name} to ${product.qty}',
                ),
              ),
            );
          },
        );
      },
    );
  }
}