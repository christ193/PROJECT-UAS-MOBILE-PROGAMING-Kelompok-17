import 'dart:convert';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';

import 'component/account.dart';
import 'component/product.dart';
import 'component/session.dart';
import 'component/theme.dart';
import 'component/transaction.dart';
import 'component/voucher.dart';
import 'api_demo_screen.dart';

class AdminDashboardScreen extends StatefulWidget {
  final VoidCallback? onNavigateHome;
  const AdminDashboardScreen({super.key, this.onNavigateHome});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  // STATE & CONTROLLERS
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final TextEditingController _searchCtrl = TextEditingController();

  // State Filter Dashboard
  String _selectedTimeRange = 'This Year';
  int _selectedYear = 2026;
  int _selectedMonth = DateTime.now().month;

  // State Filter Transactions
  String _trxTimeRange = 'All Time';
  int _trxMonth = DateTime.now().month;

  bool _isGridView = false;
  final Set<String> _expandedMenus = {};
  String _activePage = 'Home';

  // Data Bulan
  final List<Map<String, dynamic>> _monthsList = [
    {'id': 1, 'name': 'January'},
    {'id': 2, 'name': 'February'},
    {'id': 3, 'name': 'March'},
    {'id': 4, 'name': 'April'},
    {'id': 5, 'name': 'May'},
    {'id': 6, 'name': 'June'},
    {'id': 7, 'name': 'July'},
    {'id': 8, 'name': 'August'},
    {'id': 9, 'name': 'September'},
    {'id': 10, 'name': 'October'},
    {'id': 11, 'name': 'November'},
    {'id': 12, 'name': 'December'},
  ];

  final List<String> _shortMonths = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];

  // LIFECYCLE
  @override
  void initState() {
    super.initState();
    _searchCtrl.addListener(() {
      if (mounted) setState(() {});
    });
    _generateDummyDataIfEmpty();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  // Data Persistence: Menggunakan Hive Database untuk menyimpan data secara permanen
  Future<void> _generateDummyDataIfEmpty() async {
    final accountBox = Hive.box<Account>('accounts');
    final productBox = Hive.box<Product>('products');

    if (accountBox.isEmpty || productBox.isEmpty) return;

    bool hasTransaction = false;
    for (var acc in accountBox.values) {
      if (acc.transactions.isNotEmpty) {
        hasTransaction = true;
        break;
      }
    }

    if (hasTransaction) return;

    final List<dynamic> accountKeys = accountBox.keys.toList();
    final List<Product> products = productBox.values.toList();

    if (accountKeys.isEmpty || products.isEmpty) return;

    final random = Random();
    int startYear = 2026;
    int endYear = 2027;
    int accountIndex = 0;

    for (int year = startYear; year <= endYear; year++) {
      for (int month = 1; month <= 12; month++) {
        int trxCount = random.nextInt(2) + 2;

        for (int i = 0; i < trxCount; i++) {
          final randomProduct = products[random.nextInt(products.length)];
          int randomPrice = randomProduct.price;

          final accKey = accountKeys[accountIndex % accountKeys.length];
          final account = accountBox.get(accKey);

          if (account != null) {
            account.transactions.add(TransactionItem(
              transactionId: 'DUMMY-$year-$month-$i-${DateTime.now().millisecondsSinceEpoch}',
              date: DateTime(year, month, random.nextInt(28) + 1),
              totalPrice: randomPrice,
              productNames: [randomProduct.name],
              isTopUp: false,
              paymentMethod: 'QRIS',
            ));
            // Data Persistence: Menyimpan data ke database lokal (Hive)
            await account.save();
          }
          accountIndex++;
        }
      }
    }
  }

  // HANDLERS & INTENTS
  void _handleExitAdmin() {
    if (_scaffoldKey.currentState?.isDrawerOpen ?? false) {
      _scaffoldKey.currentState!.closeDrawer();
    }
    // Intents: Navigasi kembali (Pop Activity)
    Navigator.of(context).pop();
    widget.onNavigateHome?.call();
  }

  // MAIN LAYOUT
  @override
  Widget build(BuildContext context) {
    final accountBox = Hive.box<Account>('accounts');
    final current = accountBox.get(currentAccountKey.value);

    if (current == null || !current.isAdmin) {
      return Scaffold(
        appBar: AppBar(title: const Text('Akses Ditolak')),
        body: const Center(
          child: Text('Halaman ini hanya dapat diakses oleh admin terdaftar.'),
        ),
      );
    }

    return ValueListenableBuilder<bool>(
      valueListenable: appIsDarkMode,
      builder: (context, isDark, _) {
        final bg = isDark ? const Color(0xFF141C24) : const Color(0xFFF5F7FA);
        final card = isDark ? const Color(0xFF1E2832) : Colors.white;
        final text = isDark ? Colors.white : Colors.black87;

        return Scaffold(
          key: _scaffoldKey,
          backgroundColor: bg,
          // Widgets: Drawer (Menu Samping)
          drawer: MediaQuery.of(context).size.width <= 900
              ? Drawer(child: _buildSidebar(card, text))
              : null,
          // Layout: Responsive Layout Builder (Mobile/Desktop)
          body: LayoutBuilder(
            builder: (context, constraints) {
              final isWideScreen = constraints.maxWidth > 900;
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (isWideScreen) _buildSidebar(card, text),
                  Expanded(child: _buildMainContent(card, text, isWideScreen)),
                  if (constraints.maxWidth > 1200 && _activePage == 'Home')
                    _buildRightPanel(card, text),
                ],
              );
            },
          ),
        );
      },
    );
  }

  // HOME DASHBOARD
  Widget _buildHomeDashboard(Color card, Color text) {
    // Data Persistence: Membaca data transaksi secara real-time dari Hive
    return ValueListenableBuilder<Box<Account>>(
      valueListenable: Hive.box<Account>('accounts').listenable(),
      builder: (context, accountBox, _) {
        final int totalCustomers = accountBox.length;
        int totalIncome = 0;
        final List<double> monthlyIncome = List.filled(12, 0.0);
        final DateTime now = DateTime.now();

        for (final account in accountBox.values) {
          for (final trx in account.transactions) {
            if (!trx.isTopUp) {
              if (trx.date.year == _selectedYear) {
                monthlyIncome[trx.date.month - 1] += trx.totalPrice.toDouble();
              }

              bool isInclude = false;
              if (_selectedTimeRange == 'All Time') {
                isInclude = true;
              } else if (_selectedTimeRange == 'This Year') {
                if (trx.date.year == _selectedYear) isInclude = true;
              } else if (_selectedTimeRange == 'This Month' || _selectedTimeRange == 'Custom Month') {
                if (trx.date.year == _selectedYear && trx.date.month == _selectedMonth) {
                  isInclude = true;
                }
              }

              if (isInclude) totalIncome += trx.totalPrice;
            }
          }
        }

        totalIncome = max(0, totalIncome);
        double maxIncome = 1.0;
        for (final val in monthlyIncome) {
          if (val > maxIncome) maxIncome = val;
        }

        return Column(
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(color: card, borderRadius: BorderRadius.circular(12)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Textview: Menampilkan Teks Judul
                      Text('Overview', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: text)),
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            decoration: BoxDecoration(
                              border: Border.all(color: Colors.grey.shade300),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            // Spinner: DropdownButton sebagai Spinner/ComboBox filter waktu
                            child: DropdownButton<String>(
                              value: _selectedTimeRange,
                              underline: const SizedBox(),
                              icon: const Icon(Icons.keyboard_arrow_down),
                              items: ['This Year', 'This Month', 'All Time', 'Custom Month']
                                  .map((e) => DropdownMenuItem(value: e, child: Text(e, style: TextStyle(fontSize: 14, color: text))))
                                  .toList(),
                              // Event Input: Penanganan event saat dropdown dipilih
                              onChanged: (val) {
                                if (val != null) {
                                  setState(() {
                                    _selectedTimeRange = val;
                                    if (val == 'This Month') {
                                      _selectedMonth = DateTime.now().month;
                                    }
                                  });
                                }
                              },
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Expanded(child: _buildStatCard('Customers', totalCustomers.toString(), '8%', text)),
                      const SizedBox(width: 16),
                      Expanded(child: _buildStatCard('Income', 'Rp ${NumberFormat('#,###').format(totalIncome)}', '8%', text)),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            _buildIncomeChart(card, text, monthlyIncome, maxIncome, now),
          ],
        );
      },
    );
  }

  Widget _buildIncomeChart(Color card, Color text, List<double> monthlyIncome, double maxIncome, DateTime now) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: card, borderRadius: BorderRadius.circular(12)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Total Income ($_selectedYear)', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: text)),
              Row(
                children: [
                  // Button: IconButton untuk navigasi tahun
                  IconButton(icon: const Icon(Icons.chevron_left, size: 24), onPressed: () => setState(() => _selectedYear--)),
                  Text('$_selectedYear', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: text)),
                  IconButton(icon: const Icon(Icons.chevron_right, size: 24), onPressed: () => setState(() => _selectedYear++)),
                ],
              ),
            ],
          ),
          const SizedBox(height: 20),

          // PERBAIKAN BUG OVERFLOW: Membungkus dengan SingleChildScrollView horizontal
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: SizedBox(
              width: 500,
              height: 200,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: List.generate(12, (index) {
                  final double barHeight = (monthlyIncome[index] / maxIncome) * 140.0;
                  final bool isSelectedMonth = (index + 1) == _selectedMonth;
                  final bool isCurrentRealMonth = (index + 1) == now.month && _selectedYear == now.year;

                  // Gestures: InkWell untuk mendeteksi Tap/Ketukan pada batang grafik
                  return InkWell(
                    onTap: () {
                      setState(() {
                        _selectedMonth = index + 1;
                        _selectedTimeRange = 'Custom Month';
                      });
                    },
                    borderRadius: BorderRadius.circular(8),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          if (monthlyIncome[index] > 0)
                            Text('${(monthlyIncome[index] / 1000).toStringAsFixed(0)}k',
                                style: TextStyle(
                                    fontSize: 8,
                                    color: isSelectedMonth ? Colors.blue : text,
                                    fontWeight: isSelectedMonth ? FontWeight.bold : FontWeight.normal
                                )),
                          const SizedBox(height: 4),
                          Container(
                            width: 20,
                            height: barHeight < 5 && monthlyIncome[index] > 0 ? 5 : barHeight,
                            decoration: BoxDecoration(
                              color: isSelectedMonth ? Colors.blue : (isCurrentRealMonth ? Colors.blue.shade300 : Colors.blue.withOpacity(0.2)),
                              borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(_shortMonths[index], style: TextStyle(fontSize: 10, color: isSelectedMonth ? Colors.blue : text.withOpacity(0.6), fontWeight: isSelectedMonth ? FontWeight.bold : FontWeight.normal)),
                        ],
                      ),
                    ),
                  );
                }),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(String title, String value, String percentage, Color text) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: text.withOpacity(0.05), borderRadius: BorderRadius.circular(8)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(title, style: TextStyle(color: text.withOpacity(0.7), fontSize: 13)),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(color: Colors.green.withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
                child: Text(percentage, style: const TextStyle(color: Colors.green, fontSize: 12, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(value, style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: text)),
        ],
      ),
    );
  }

  // SIDEBAR & MENUS
  Widget _buildSidebar(Color card, Color text) {
    return Container(
      width: 240,
      color: card,
      padding: const EdgeInsets.symmetric(vertical: 20),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                const Icon(Icons.circle, color: Colors.green, size: 24),
                const SizedBox(width: 8),
                Text('NUVORA', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, fontStyle: FontStyle.italic, color: text)),
              ],
            ),
          ),
          const SizedBox(height: 30),
          Expanded(
            // Views: ListView (Menampilkan daftar menu)
            child: ListView(
              children: [
                _buildMenuItem(Icons.home_outlined, 'Home', _activePage == 'Home', text, onTap: () => setState(() => _activePage = 'Home')),
                _buildExpandableMenu(Icons.shopping_bag_outlined, 'Products', text, ['All Products', 'Add Product', 'Categories'], onSubItemTap: (sub) {
                  if (sub == 'Add Product') {
                    _showCreateDialog('Product');
                  } else {
                    setState(() => _activePage = sub);
                  }
                }),
                _buildExpandableMenu(Icons.people_outline, 'Customers', text, ['Customer List', 'Reviews'], onSubItemTap: (sub) => setState(() => _activePage = sub)),
                _buildExpandableMenu(Icons.storefront_outlined, 'Shop', text, ['My Shop'], onSubItemTap: (sub) => setState(() => _activePage = sub)),
                _buildExpandableMenu(Icons.pie_chart_outline, 'Income', text, ['Overview', 'Transactions'], onSubItemTap: (sub) {
                  if (sub == 'Overview') {
                    setState(() => _activePage = 'Home');
                  } else {
                    setState(() => _activePage = sub);
                  }
                }),
                _buildExpandableMenu(Icons.campaign_outlined, 'Promote', text, ['Discounts'], onSubItemTap: (sub) => setState(() => _activePage = sub)),
                const Divider(),
                _buildMenuItem(
                  Icons.cloud_download_outlined,
                  'API Test',
                  false,
                  text,
                  // Intents: Navigator.push (Pindah Activity / Intent)
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ApiDemoScreen())),
                ),
              ],
            ),
          ),
          const Divider(),
          _buildMenuItem(Icons.logout, 'LOGOUT', false, text, onTap: _handleExitAdmin),
        ],
      ),
    );
  }

  Widget _buildMenuItem(IconData icon, String title, bool isActive, Color text, {Widget? trailing, VoidCallback? onTap}) {
    final color = isActive ? Colors.blue : text.withOpacity(0.6);
    // Gesture Detector: InkWell untuk mendeteksi ketukan pada menu
    return InkWell(
      onTap: onTap ?? () {},
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        decoration: BoxDecoration(
          border: isActive ? const Border(left: BorderSide(color: Colors.blue, width: 4)) : null,
          color: isActive ? Colors.blue.withOpacity(0.05) : Colors.transparent,
        ),
        child: Row(
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(width: 16),
            Expanded(child: Text(title, style: TextStyle(color: color, fontWeight: isActive ? FontWeight.bold : FontWeight.normal))),
            if (trailing != null) trailing,
          ],
        ),
      ),
    );
  }

  Widget _buildExpandableMenu(IconData icon, String title, Color text, List<String> subItems, {Function(String)? onSubItemTap}) {
    final isExpanded = _expandedMenus.contains(title);
    final color = text.withOpacity(0.6);
    return Column(
      children: [
        // Gesture Detector: InkWell
        InkWell(
          onTap: () {
            setState(() {
              if (isExpanded) {
                _expandedMenus.remove(title);
              } else {
                _expandedMenus.add(title);
              }
            });
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
            child: Row(
              children: [
                Icon(icon, color: color, size: 20),
                const SizedBox(width: 16),
                Expanded(child: Text(title, style: TextStyle(color: color))),
                Icon(isExpanded ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down, color: color, size: 16),
              ],
            ),
          ),
        ),
        if (isExpanded)
          Padding(
            padding: const EdgeInsets.only(left: 50, bottom: 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: subItems.map((sub) {
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  // Gesture Detector
                  child: InkWell(
                    onTap: () => onSubItemTap?.call(sub),
                    child: Text(sub, style: TextStyle(color: text.withOpacity(0.5), fontSize: 13)),
                  ),
                );
              }).toList(),
            ),
          ),
      ],
    );
  }

  Widget _buildMainContent(Color card, Color text, bool isWide) {
    Widget pageContent;
    switch (_activePage) {
      case 'Home':
        pageContent = _buildHomeDashboard(card, text);
        break;
      case 'All Products':
      case 'My Shop':
        pageContent = _buildProductsList(card, text);
        break;
      case 'Categories':
        pageContent = _buildCategoriesList(card, text);
        break;
      case 'Customer List':
        pageContent = _buildCustomerList(card, text);
        break;
      case 'Reviews':
        pageContent = _buildReviewsList(card, text);
        break;
      case 'Transactions':
        pageContent = _buildTransactionsList(card, text);
        break;
      case 'Discounts':
        pageContent = _buildDiscountsList(card, text);
        break;
      default:
        pageContent = _buildHomeDashboard(card, text);
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildTopBar(card, text, isWide),
          const SizedBox(height: 24),
          Text(_activePage == 'Home' ? 'Dashboard' : _activePage, style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: text)),
          const SizedBox(height: 20),
          pageContent,
        ],
      ),
    );
  }

  // PRODUCTS & CATEGORIES
  Widget _buildProductsList(Color card, Color text) {
    // Data Persistence: Membaca data produk secara real-time
    return ValueListenableBuilder<Box<Product>>(
      valueListenable: Hive.box<Product>('products').listenable(),
      builder: (context, box, _) {
        final query = _searchCtrl.text.trim().toLowerCase();
        final products = box.values.where((p) {
          if (query.isEmpty) return true;
          return p.name.toLowerCase().contains(query) || p.brand.toLowerCase().contains(query) || p.category.toLowerCase().contains(query);
        }).toList();

        if (products.isEmpty) return Padding(padding: const EdgeInsets.all(20.0), child: Text('Produk dengan kata kunci "$query" tidak ditemukan.', style: TextStyle(color: text)));

        return Wrap(
          spacing: 16,
          runSpacing: 16,
          children: products.map((p) {
            return Container(
              width: 200,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: card, borderRadius: BorderRadius.circular(12)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    height: 120,
                    width: double.infinity,
                    decoration: BoxDecoration(color: Colors.grey.shade200, borderRadius: BorderRadius.circular(8)),
                    child: ClipRRect(borderRadius: BorderRadius.circular(8), child: _buildProductImage(p.img)),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(child: Text(p.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontWeight: FontWeight.bold, color: text))),
                      // Gesture Detector: Untuk tombol hapus
                      InkWell(onTap: () => _showDeleteProductConfirmation(p.prodid, p.name), child: const Padding(padding: EdgeInsets.only(left: 8.0), child: Icon(Icons.delete_outline, color: Colors.red, size: 20))),
                    ],
                  ),
                  Text(p.category, style: TextStyle(fontSize: 11, color: text.withOpacity(0.6))),
                  const SizedBox(height: 4),
                  Text('Rp ${NumberFormat('#,###').format(p.price)}', style: const TextStyle(color: Colors.blue, fontWeight: FontWeight.bold)),
                ],
              ),
            );
          }).toList(),
        );
      },
    );
  }

  Widget _buildProductImage(String imgString) {
    // Widgets: Image (Image.memory, Image.network, Image.asset)
    if (imgString.startsWith('data:image')) {
      return Image.memory(base64Decode(imgString.split(',').last), fit: BoxFit.cover, errorBuilder: (_, __, ___) => const Icon(Icons.broken_image, color: Colors.grey));
    } else if (imgString.startsWith('http')) {
      return Image.network(imgString, fit: BoxFit.cover, errorBuilder: (_, __, ___) => const Icon(Icons.image));
    } else {
      return Image.asset(imgString, fit: BoxFit.cover, errorBuilder: (_, __, ___) => const Icon(Icons.image));
    }
  }

  void _showDeleteProductConfirmation(String prodId, String prodName) {
    // Widgets: Dialog (AlertDialog)
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Produk'),
        content: Text('Yakin ingin menghapus produk "$prodName" dari toko?'),
        actions: [
          // Button: TextButton
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
          // Button: ElevatedButton
          ElevatedButton(
            onPressed: () {
              // Data Persistence: Hapus data dari Hive
              Hive.box<Product>('products').delete(prodId);
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Produk berhasil dihapus'), backgroundColor: Colors.green));
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Hapus', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoriesList(Color card, Color text) {
    return ValueListenableBuilder<Box<Product>>(
      valueListenable: Hive.box<Product>('products').listenable(),
      builder: (context, box, _) {
        final Map<String, List<Product>> grouped = {};
        for (final p in box.values) {
          grouped.putIfAbsent(p.category, () => []).add(p);
        }

        return Column(
          children: grouped.entries.map((entry) {
            return Container(
              margin: const EdgeInsets.only(bottom: 16),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: card, borderRadius: BorderRadius.circular(12)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Kategori: ${entry.key}', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: text)),
                  const Divider(),
                  ...entry.value.map((p) {
                    return ListTile(
                      leading: const Icon(Icons.shopping_bag, color: Colors.blue),
                      title: Text(p.name, style: TextStyle(color: text)),
                      trailing: Text('Rp ${p.price}', style: TextStyle(color: text)),
                    );
                  }).toList(),
                ],
              ),
            );
          }).toList(),
        );
      },
    );
  }

  // CUSTOMERS & TRANSACTIONS
  Widget _buildCustomerList(Color card, Color text) {
    return ValueListenableBuilder<Box<Account>>(
      valueListenable: Hive.box<Account>('accounts').listenable(),
      builder: (context, box, _) {
        if (box.isEmpty) return const Center(child: Text('Belum ada customer.'));

        // Views: ListView.builder
        return ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: box.length,
          itemBuilder: (context, index) {
            final acc = box.getAt(index) as Account;
            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              decoration: BoxDecoration(color: card, borderRadius: BorderRadius.circular(12)),
              // Widgets: ExpansionTile
              child: ExpansionTile(
                leading: CircleAvatar(child: Text(acc.username[0].toUpperCase())),
                title: Text(acc.username, style: TextStyle(fontWeight: FontWeight.bold, color: text)),
                subtitle: Text(acc.email, style: TextStyle(color: text.withOpacity(0.6))),
                trailing: const Icon(Icons.expand_more),
                children: acc.transactions.isEmpty
                    ? []
                    : acc.transactions.map((trx) {
                  String status = 'Terkonfirmasi';
                  Color statusColor = Colors.green;
                  if (trx.paymentMethod.contains('COD')) {
                    status = 'COD (Belum Bayar)';
                    statusColor = Colors.orange;
                  } else if (trx.paymentMethod.contains('Saldo')) {
                    status = 'Lunas (Saldo)';
                  }
                  return ListTile(
                    title: Text(trx.productNames.join(', '), style: TextStyle(fontSize: 13, color: text)),
                    subtitle: Text('${DateFormat('dd/MM/yyyy').format(trx.date)} • Rp ${NumberFormat('#,###').format(trx.totalPrice)}'),
                    trailing: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(color: statusColor.withOpacity(0.2), borderRadius: BorderRadius.circular(8)),
                      child: Text(status, style: TextStyle(fontSize: 10, color: statusColor, fontWeight: FontWeight.bold)),
                    ),
                  );
                }).toList(),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildTransactionsList(Color card, Color text) {
    return ValueListenableBuilder<Box<Account>>(
      valueListenable: Hive.box<Account>('accounts').listenable(),
      builder: (context, box, _) {
        final List<Map<String, dynamic>> allTrx = [];
        final DateTime now = DateTime.now();

        for (final acc in box.values) {
          for (final trx in acc.transactions) {
            if (!trx.isTopUp) {
              bool isInclude = false;
              if (_trxTimeRange == 'All Time') {
                isInclude = true;
              } else if (_trxTimeRange == 'This Year') {
                if (trx.date.year == now.year) isInclude = true;
              } else if (_trxTimeRange == 'This Month') {
                if (trx.date.year == now.year && trx.date.month == now.month) isInclude = true;
              } else if (_trxTimeRange == 'Custom Month') {
                if (trx.date.year == now.year && trx.date.month == _trxMonth) isInclude = true;
              }

              if (isInclude) {
                allTrx.add({'user': acc.username, 'trx': trx});
              }
            }
          }
        }

        allTrx.sort((a, b) => (b['trx'] as TransactionItem).date.compareTo((a['trx'] as TransactionItem).date));

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Riwayat Transaksi', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: text)),
                Row(
                  children: [
                    if (_trxTimeRange != 'All Time' && _trxTimeRange != 'This Year')
                      Container(
                        margin: const EdgeInsets.only(right: 8),
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        decoration: BoxDecoration(
                          color: card,
                          border: Border.all(color: Colors.grey.shade300),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        // Spinner: DropdownButton
                        child: DropdownButton<int>(
                          value: _trxMonth,
                          underline: const SizedBox(),
                          icon: const Icon(Icons.keyboard_arrow_down),
                          items: _monthsList.map((m) {
                            return DropdownMenuItem<int>(
                              value: m['id'],
                              child: Text(m['name'], style: TextStyle(fontSize: 14, color: text)),
                            );
                          }).toList(),
                          // Event Input
                          onChanged: (val) {
                            if (val != null) {
                              setState(() {
                                _trxMonth = val;
                                _trxTimeRange = 'Custom Month';
                              });
                            }
                          },
                        ),
                      ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      decoration: BoxDecoration(
                        color: card,
                        border: Border.all(color: Colors.grey.shade300),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      // Spinner: DropdownButton
                      child: DropdownButton<String>(
                        value: _trxTimeRange,
                        underline: const SizedBox(),
                        icon: const Icon(Icons.keyboard_arrow_down),
                        items: ['This Year', 'This Month', 'All Time', 'Custom Month']
                            .map((e) => DropdownMenuItem(value: e, child: Text(e, style: TextStyle(fontSize: 14, color: text))))
                            .toList(),
                        onChanged: (val) {
                          if (val != null) {
                            setState(() {
                              _trxTimeRange = val;
                              if (val == 'This Month') _trxMonth = DateTime.now().month;
                            });
                          }
                        },
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 16),

            if (allTrx.isEmpty)
              Padding(
                padding: const EdgeInsets.all(20.0),
                child: Center(child: Text('Belum ada transaksi untuk periode ini.', style: TextStyle(color: text))),
              )
            else
            // Views: ListView.builder
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: allTrx.length,
                itemBuilder: (context, index) {
                  final data = allTrx[index];
                  final trx = data['trx'] as TransactionItem;

                  return Card(
                    color: card,
                    margin: const EdgeInsets.only(bottom: 8),
                    child: ListTile(
                      leading: const Icon(Icons.receipt_long, color: Colors.blue),
                      title: Text(data['user'], style: TextStyle(fontWeight: FontWeight.bold, color: text)),
                      subtitle: Text('${trx.productNames.join(', ')} • ${DateFormat('dd MMM yyyy').format(trx.date)}'),
                      trailing: Text('Rp ${NumberFormat('#,###').format(trx.totalPrice)}', style: const TextStyle(color: Colors.blue, fontWeight: FontWeight.bold)),
                    ),
                  );
                },
              ),
          ],
        );
      },
    );
  }

  // REVIEWS & DISCOUNTS
  Widget _buildReviewsList(Color card, Color text) {
    final query = _searchCtrl.text.trim().toLowerCase();
    return ValueListenableBuilder<Box<Product>>(
      valueListenable: Hive.box<Product>('products').listenable(),
      builder: (context, productBox, _) {
        final reviewed = productBox.values.where((p) {
          if (p.review.isEmpty) return false;
          if (query.isEmpty) return true;
          return p.name.toLowerCase().contains(query);
        }).toList();

        if (reviewed.isEmpty) return Padding(padding: const EdgeInsets.all(20.0), child: Center(child: Text(query.isEmpty ? 'Belum ada review.' : 'Tidak ada review untuk "$query".', style: TextStyle(color: text))));

        return ValueListenableBuilder<Box<Account>>(
          valueListenable: Hive.box<Account>('accounts').listenable(),
          builder: (context, accountBox, _) {
            return ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: reviewed.length,
              itemBuilder: (context, index) {
                final p = reviewed[index];
                String reviewerName = 'Anonim';
                for (final acc in accountBox.values) {
                  bool hasBought = acc.transactions.any((trx) => !trx.isTopUp && trx.productNames.any((name) => name.contains(p.name)));
                  if (hasBought) {
                    reviewerName = acc.username;
                    break;
                  }
                }
                return Card(
                  color: card,
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    leading: CircleAvatar(backgroundColor: Colors.blue, child: Text(reviewerName[0].toUpperCase(), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold))),
                    title: Text(p.name, style: TextStyle(fontWeight: FontWeight.bold, color: text)),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(reviewerName, style: TextStyle(fontWeight: FontWeight.w600, color: text.withOpacity(0.8), fontSize: 12)),
                            const SizedBox(width: 8),
                            Row(children: List.generate(5, (i) => Icon(i < p.rating ? Icons.star : Icons.star_border, color: Colors.amber, size: 14))),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text('"${p.review}"', style: TextStyle(fontStyle: FontStyle.italic, color: text.withOpacity(0.8))),
                      ],
                    ),
                  ),
                );
              },
            );
          },
        );
      },
    );
  }

  Widget _buildDiscountsList(Color card, Color text) {
    return ValueListenableBuilder<Box<Voucher>>(
      valueListenable: Hive.box<Voucher>('vouchers').listenable(),
      builder: (context, box, _) {
        final vouchers = box.values.toList();
        if (vouchers.isEmpty) {
          return Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              children: [
                Icon(Icons.local_offer_outlined, size: 64, color: Colors.grey.shade400),
                const SizedBox(height: 16),
                Text('Belum ada voucher.', style: TextStyle(color: text)),
                const SizedBox(height: 8),
                Text('Tambahkan voucher baru lewat tombol Create.', style: TextStyle(fontSize: 12, color: text.withOpacity(0.6))),
              ],
            ),
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(padding: const EdgeInsets.only(bottom: 12.0), child: Text('${vouchers.length} voucher aktif', style: TextStyle(fontSize: 12, color: text.withOpacity(0.6)))),
            ...vouchers.map((v) {
              final String valueLabel = v.isPercentage ? '${v.discountValue.toStringAsFixed(0)}%' : 'Rp ${NumberFormat('#,###').format(v.discountValue)}';
              return Card(
                color: card,
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  leading: const Icon(Icons.local_offer, color: Colors.orange),
                  title: Text(v.code, style: TextStyle(fontWeight: FontWeight.bold, color: text)),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(v.description),
                      const SizedBox(height: 2),
                      Text('Min. belanja: Rp ${NumberFormat('#,###').format(v.minSpend)}', style: TextStyle(fontSize: 11, color: text.withOpacity(0.6))),
                    ],
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(valueLabel, style: const TextStyle(color: Colors.green, fontWeight: FontWeight.bold)),
                      const SizedBox(width: 6),
                      IconButton(tooltip: 'Hapus voucher', icon: const Icon(Icons.delete_outline, color: Colors.red), onPressed: () => _showDeleteVoucherConfirmation(v.code, v.description)),
                    ],
                  ),
                ),
              );
            }),
          ],
        );
      },
    );
  }

  void _showDeleteVoucherConfirmation(String code, String description) {
    // Widgets: Dialog
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Voucher'),
        content: Text('Yakin ingin menghapus voucher "$code"?\n\n$description\n\nTindakan ini tidak dapat dibatalkan.'),
        actions: [
          // Button
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
          ElevatedButton(
            onPressed: () {
              // Data Persistence: Menghapus voucher dari database Hive
              Hive.box<Voucher>('vouchers').delete(code);
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Voucher $code berhasil dihapus'), backgroundColor: Colors.green));
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Hapus', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  // TOP BAR
  Widget _buildTopBar(Color card, Color text, bool isWide) {
    return Row(
      children: [
        if (!isWide) Builder(builder: (context) => IconButton(icon: Icon(Icons.menu, color: text), onPressed: () => _scaffoldKey.currentState?.openDrawer())),
        Expanded(
          child: Container(
            height: 45,
            decoration: BoxDecoration(color: card, borderRadius: BorderRadius.circular(8)),
            // Edit Text: TextField untuk pencarian
            child: TextField(
              controller: _searchCtrl,
              // Event Input: onChanged
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                hintText: 'Cari nama produk / kategori',
                prefixIcon: const Icon(Icons.search, size: 20),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide.none),
                contentPadding: const EdgeInsets.symmetric(vertical: 0),
                suffixIcon: _searchCtrl.text.isNotEmpty
                    ? IconButton(icon: const Icon(Icons.clear, size: 18), onPressed: () { _searchCtrl.clear(); setState(() {}); })
                    : null,
              ),
            ),
          ),
        ),
        const SizedBox(width: 16),
        // Button: ElevatedButton untuk Create
        ElevatedButton.icon(
          onPressed: () => _showCreateDialog('Product'),
          icon: const Icon(Icons.add, size: 18),
          label: const Text('Create'),
          style: ElevatedButton.styleFrom(backgroundColor: Colors.blue, foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))),
        ),
        const SizedBox(width: 16),
        // Button: IconButton untuk ganti tema
        IconButton(tooltip: 'Ganti tema', onPressed: () => appIsDarkMode.value = !appIsDarkMode.value, icon: Icon(appIsDarkMode.value ? Icons.light_mode : Icons.dark_mode, color: text)),
        const SizedBox(width: 8),
        // Gesture Detector: InkWell untuk ganti akun
        InkWell(
          onTap: _showSwitchAccountModal,
          borderRadius: BorderRadius.circular(20),
          child: const CircleAvatar(backgroundColor: Colors.blue, child: Icon(Icons.person, color: Colors.white)),
        ),
      ],
    );
  }

  void _showSwitchAccountModal() {
    final accountBox = Hive.box<Account>('accounts');
    // Widgets: BottomSheet
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Ganti Akun', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              Flexible(
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: accountBox.length,
                  itemBuilder: (context, index) {
                    final acc = accountBox.getAt(index) as Account;
                    final isActive = acc.email.toLowerCase() == currentAccountKey.value?.toLowerCase();
                    return ListTile(
                      leading: CircleAvatar(backgroundColor: isActive ? Colors.blue : Colors.grey, child: const Icon(Icons.person, color: Colors.white)),
                      title: Text(acc.username, style: const TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Text(acc.email),
                      trailing: isActive ? const Icon(Icons.check_circle, color: Colors.green) : null,
                      onTap: () {
                        currentAccountKey.value = acc.email.toLowerCase();
                        Navigator.pop(context);
                        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Berhasil beralih ke akun: ${acc.username}'), backgroundColor: Colors.green, duration: const Duration(seconds: 2)));
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // RIGHT PANEL (REKOMENDASI)
  Widget _buildRightPanel(Color card, Color text) {
    return Container(
      width: 320,
      padding: const EdgeInsets.all(24),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(color: card, borderRadius: BorderRadius.circular(12)),
        child: ValueListenableBuilder<Box<Product>>(
          valueListenable: Hive.box<Product>('products').listenable(),
          builder: (context, box, _) {
            final query = _searchCtrl.text.trim().toLowerCase();
            var recommendedProducts = box.values.where((p) {
              if (query.isEmpty) return true;
              return p.name.toLowerCase().contains(query) || p.category.toLowerCase().contains(query);
            }).toList();
            recommendedProducts = recommendedProducts.take(7).toList();

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Rekomendasi Produk', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: text)),
                    IconButton(icon: Icon(_isGridView ? Icons.view_list : Icons.grid_view, size: 20, color: text), onPressed: () => setState(() => _isGridView = !_isGridView)),
                  ],
                ),
                const SizedBox(height: 12),
                if (recommendedProducts.isEmpty)
                  Padding(padding: const EdgeInsets.symmetric(vertical: 20), child: Center(child: Text('Produk tidak ditemukan', style: TextStyle(color: text.withOpacity(0.6)))))
                else if (_isGridView)
                  Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: recommendedProducts.map((p) {
                      return SizedBox(
                        width: 120,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              height: 120,
                              width: 120,
                              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(8)),
                              child: ClipRRect(borderRadius: BorderRadius.circular(8), child: _buildProductImage(p.img)),
                            ),
                            const SizedBox(height: 4),
                            Text(p.name, maxLines: 2, overflow: TextOverflow.ellipsis, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11, color: text)),
                            Text('Rp ${NumberFormat('#,###').format(p.price)}', style: const TextStyle(color: Colors.blue, fontSize: 11, fontWeight: FontWeight.bold)),
                          ],
                        ),
                      );
                    }).toList(),
                  )
                else
                  Column(
                    children: recommendedProducts.map((p) {
                      return Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        child: Row(
                          children: [
                            Container(
                              width: 50,
                              height: 50,
                              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(8)),
                              child: ClipRRect(borderRadius: BorderRadius.circular(8), child: _buildProductImage(p.img)),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(p.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: text)),
                                  Text('Rp ${NumberFormat('#,###').format(p.price)}', style: const TextStyle(color: Colors.blue, fontSize: 12, fontWeight: FontWeight.bold)),
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }

  // CREATE DIALOG
  void _showCreateDialog(String initialType) {
    String type = initialType;
    String? base64Image;
    bool isUploading = false;

    final nameCtrl = TextEditingController();
    final priceCtrl = TextEditingController();
    final codeCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    final discountCtrl = TextEditingController();
    final minSpendCtrl = TextEditingController();
    final maxDiscountCtrl = TextEditingController();
    bool isPercentage = false;

    // Widgets: Dialog Form Input
    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            void snack(String msg) {
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg), backgroundColor: Colors.red));
            }

            // Pickers: Image Picker (Mengambil gambar dari galeri)
            Future<void> pickImage() async {
              setDialogState(() => isUploading = true);
              try {
                final picker = ImagePicker();
                final XFile? image = await picker.pickImage(source: ImageSource.gallery);
                if (image != null) {
                  final bytes = await image.readAsBytes();
                  setDialogState(() { base64Image = 'data:image/png;base64,${base64Encode(bytes)}'; });
                }
              } catch (e) {
                snack('Gagal mengambil gambar: $e');
              } finally {
                setDialogState(() => isUploading = false);
              }
            }

            void onSave() {
              if (type == 'Product') {
                if (nameCtrl.text.trim().isEmpty || priceCtrl.text.trim().isEmpty) {
                  snack('Nama dan Harga wajib diisi!');
                  return;
                }
                final price = int.tryParse(priceCtrl.text) ?? 0;
                if (price <= 0) {
                  snack('Harga harus lebih dari 0!');
                  return;
                }
                final newProd = Product(prodid: 'P${DateTime.now().millisecondsSinceEpoch}', name: nameCtrl.text.trim(), brand: 'Admin', price: price, desc: 'Produk Baru', img: base64Image ?? 'images/default.jpg', category: 'Accessories');
                // Data Persistence: Menyimpan produk baru ke database Hive
                Hive.box<Product>('products').put(newProd.prodid, newProd);
              } else {
                final code = codeCtrl.text.trim().toUpperCase();
                if (code.isEmpty) {
                  snack('Kode voucher wajib diisi!');
                  return;
                }
                if (Hive.box<Voucher>('vouchers').containsKey(code)) {
                  snack('Kode voucher sudah digunakan!');
                  return;
                }
                final disc = double.tryParse(discountCtrl.text) ?? 0;
                if (disc <= 0) {
                  snack('Nilai diskon harus lebih dari 0!');
                  return;
                }
                if (isPercentage && disc > 100) {
                  snack('Diskon persen tidak boleh lebih dari 100%!');
                  return;
                }
                final minSpend = int.tryParse(minSpendCtrl.text) ?? 0;
                final maxDiscount = double.tryParse(maxDiscountCtrl.text) ?? 0;
                final newVoucher = Voucher(code: code, description: descCtrl.text.trim().isEmpty ? (isPercentage ? 'Diskon ${disc.toStringAsFixed(0)}%' : 'Diskon Rp ${NumberFormat('#,###').format(disc)}') : descCtrl.text.trim(), isPercentage: isPercentage, discountValue: disc, maxDiscount: maxDiscount, minSpend: minSpend, validUntil: DateTime.now().add(const Duration(days: 30)));
                // Data Persistence: Menyimpan voucher baru
                Hive.box<Voucher>('vouchers').put(newVoucher.code, newVoucher);
              }

              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$type berhasil ditambahkan!'), backgroundColor: Colors.green));
            }

            return AlertDialog(
              title: const Text('Create New Item'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        // Radio: RadioButton pilihan tipe
                        Radio<String>(value: 'Product', groupValue: type, onChanged: (v) => setDialogState(() => type = v!)),
                        const Text('Product'),
                        const SizedBox(width: 12),
                        Radio<String>(value: 'Voucher', groupValue: type, onChanged: (v) => setDialogState(() => type = v!)),
                        const Text('Voucher'),
                      ],
                    ),
                    const SizedBox(height: 10),
                    if (type == 'Product') ...[
                      // Edit Text: TextField untuk input nama dan harga
                      TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Product Name')),
                      TextField(controller: priceCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Price (Angka)')),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          // Button: OutlinedButton
                          OutlinedButton.icon(
                            onPressed: isUploading ? null : pickImage,
                            icon: isUploading ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2)) : const Icon(Icons.upload_file, size: 18),
                            label: Text(isUploading ? 'Memuat...' : (base64Image == null ? 'Upload Foto' : 'Ganti Foto'), style: const TextStyle(fontSize: 12)),
                          ),
                          const SizedBox(width: 8),
                          if (base64Image != null) ClipRRect(borderRadius: BorderRadius.circular(4), child: Image.memory(base64Decode(base64Image!.split(',').last), width: 45, height: 45, fit: BoxFit.cover)),
                        ],
                      ),
                    ] else ...[
                      TextField(controller: codeCtrl, textCapitalization: TextCapitalization.characters, decoration: const InputDecoration(labelText: 'Voucher Code (unik)')),
                      TextField(controller: descCtrl, decoration: const InputDecoration(labelText: 'Description (opsional)')),
                      const SizedBox(height: 12),
                      const Text('Tipe Diskon:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                      Row(
                        children: [
                          Radio<bool>(value: false, groupValue: isPercentage, onChanged: (v) => setDialogState(() => isPercentage = v ?? false)),
                          const Text('Nominal (Rp)'),
                          const SizedBox(width: 12),
                          Radio<bool>(value: true, groupValue: isPercentage, onChanged: (v) => setDialogState(() => isPercentage = v ?? false)),
                          const Text('Persentase (%)'),
                        ],
                      ),
                      TextField(controller: discountCtrl, keyboardType: TextInputType.number, decoration: InputDecoration(labelText: isPercentage ? 'Diskon (0 - 100)' : 'Diskon (Rp)', hintText: isPercentage ? 'contoh: 100 untuk 100%' : 'contoh: 50000', helperText: isPercentage ? 'Maksimal 100%' : 'Nominal potongan')),
                      TextField(controller: minSpendCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Min. Belanja (Rp) — opsional', hintText: '0')),
                      if (isPercentage) ...[
                        const SizedBox(height: 8),
                        TextField(controller: maxDiscountCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Batas Maks. Diskon (Rp)', helperText: 'Isi 0 jika diskon tanpa batas atas', hintText: '0')),
                      ],
                    ],
                  ],
                ),
              ),
              actions: [
                TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
                ElevatedButton(onPressed: onSave, child: const Text('Create')),
              ],
            );
          },
        );
      },
    );
  }
}