import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'component/product.dart';
import 'productdetail.dart';
import 'filter_screen.dart';

class Search extends StatefulWidget {
  const Search({super.key});

  @override
  State<Search> createState() => _SearchState();
}

class _SearchState extends State<Search> {
  // STATE PENCARIAN
  String query = '';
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
    }
  }

  // LOGIKA FILTER & SORT
  List<Product> _applyFilterAndSort(Iterable<Product> products) {
    final filtered = products.where((product) {
      final matchesQuery = product.name.toLowerCase().contains(query) ||
          product.brand.toLowerCase().contains(query);
      final matchesCategory = selectedCategory == 'All' ||
          product.category.toLowerCase() == selectedCategory.toLowerCase();
      final passesFilter = categoryFilter[product.category] ?? true;
      return matchesQuery && matchesCategory && passesFilter;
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
    return Scaffold(
      appBar: AppBar(
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('CARI PRODUK',
                style: TextStyle(
                    fontWeight: FontWeight.bold, fontSize: 25)),
            Text('Temukan barang yang kamu cari',
                style: TextStyle(fontSize: 10)),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.tune),
            onPressed: _openFilter,
          ),
        ],
      ),
      body: Container(
        padding: const EdgeInsets.all(10),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildSearchField(),
              const SizedBox(height: 15),
              _buildCategoryBar(),
              const SizedBox(height: 15),
              _buildProductList(),
            ],
          ),
        ),
      ),
    );
  }

  // WIDGET: INPUT PENCARIAN
  Widget _buildSearchField() {
    return TextField(
      decoration: InputDecoration(
        hintText: 'Cari nama atau brand produk...',
        prefixIcon: const Icon(Icons.search),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
        ),
      ),
      onChanged: (val) {
        setState(() => query = val.toLowerCase());
      },
    );
  }

  // WIDGET: BAR KATEGORI
  Widget _buildCategoryBar() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Kategori',
            style:
            TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        SizedBox(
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
        ),
      ],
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
              child: Text('Produk tidak ditemukan.'),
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
                builder: (_) => ProductDetail(product: product),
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