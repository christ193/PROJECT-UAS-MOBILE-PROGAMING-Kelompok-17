import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'beranda.dart';
import 'cart.dart';
import 'component/account.dart';
import 'component/admin_stats.dart';
import 'component/expedition.dart';
import 'component/product.dart';
import 'component/session.dart';
import 'component/theme.dart';
import 'component/transaction.dart';
import 'component/voucher.dart';
import 'login.dart';
import 'profile.dart';
import 'search.dart';
import 'wishlist.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();
  await initializeDateFormatting('id_ID', null);

  // REGISTER ADAPTERS
  Hive.registerAdapter(ProductAdapter());
  Hive.registerAdapter(TransactionItemAdapter());
  Hive.registerAdapter(AccountAdapter());
  Hive.registerAdapter(ExpeditionAdapter());
  Hive.registerAdapter(VoucherAdapter());
  Hive.registerAdapter(AdminStatsAdapter());

  // OPEN BOXES
  final productBox = await Hive.openBox<Product>('products');
  final accountBox = await Hive.openBox<Account>('accounts');
  final expeditionBox = await Hive.openBox<Expedition>('expeditions');
  final voucherBox = await Hive.openBox<Voucher>('vouchers');
  await Hive.openBox<AdminStats>('admin_stats');

  if (accountBox.containsKey('user@gmail.com')) {
    await accountBox.delete('user@gmail.com');
    print("Akun USER berhasil dihapus secara permanen dari database.");
  }

  // 2 AKUN — Admin terdaftar
  if (accountBox.isEmpty) {
    final List<Account> initialAccounts = [
      Account(
        username: 'Christian Yohanes',
        email: 'Christian.825230093@stu.untar.ac.id',
        password: 'Admin123',
        saldo: 0,
        isAdmin: true,
      ),
      Account(
        username: 'Justin Weiry Halim',
        email: 'Justin.825240023@stu.untar.ac.id',
        password: 'Admin123',
        saldo: 0,
        isAdmin: true,
      ),
      Account(
        username: 'Reyhan Kardianto',
        email: 'Reyhan.825230024@stu.untar.ac.id',
        password: 'Admin123',
        saldo: 0,
        isAdmin: false,
      ),
    ];
    for (var acc in initialAccounts) {
      await accountBox.put(acc.email.toLowerCase(), acc);
    }
  }

  // PRODUK
  if (productBox.isEmpty) {
    final List<Product> initialProducts = [
      Product(
        prodid: 'P001',
        name: 'FONIX REXUS F80',
        brand: 'REXUS',
        price: 600000,
        img: 'images/Fonix F80.jpg',
        desc:
        'FONIX REXUS F80 merupakan Headphone nirkabel yang cocok digunakan untuk gaming dan multimedia.',
        category: 'Headset',
      ),
      Product(
        prodid: 'P002',
        name: 'LOGITECH G304',
        brand: 'Logitech',
        price: 600000,
        img: 'images/LOGITECH G304.jpg',
        desc:
        'LOGITECH G304 merupakan mouse nirkabel yang praktis digunakan untuk laptop dan PC.',
        category: 'Mouse',
      ),
      Product(
        prodid: 'P003',
        name: 'MECH KEYBOARD K1',
        brand: 'LOGITECH',
        price: 850000,
        img: 'images/MECH KEYBOARD K1.jpg',
        desc: 'Mechanical RGB Keyboard with blue switches.',
        category: 'Keyboard',
      ),
      Product(
        prodid: 'P004',
        name: 'AUDIO MONITOR M20',
        brand: 'AUDIO-TECHNICA',
        price: 950000,
        img: 'images/AUDIO MONITOR M20.jpg',
        desc: 'Professional Studio Monitor Headphones.',
        category: 'Headset',
      ),
      Product(
        prodid: 'P005',
        name: 'RGB MOUSEPAD XL',
        brand: 'REXUS',
        price: 120000,
        img: 'images/RGB MOUSEPAD XL.jpg',
        desc: 'Large Desk Mat with customizable RGB borders.',
        category: 'Accessories',
      ),
      Product(
        prodid: 'P006',
        name: 'Logitech MX Brio Webcam Streaming UHD',
        brand: 'LOGITECH',
        price: 3263250,
        img: 'images/Logitech MX Brio Webcam Streaming UHD.jpg',
        desc:
        'Logitech MX Brio Webcam Streaming & Kolaborasi dilengkapi dengan Ultra HD 4K, 1080p pada 60 FPS, Mikrofon Noise Reduction Ganda dan Show Mode.',
        category: 'Accessories',
      ),
      Product(
        prodid: 'P007',
        name: 'H85 Headset Gaming',
        brand: 'H85 Headset Gaming',
        price: 148500,
        img: 'images/H85 Headset Gaming.jpg',
        desc:
        'H85 Headset Gaming adalah pilihan tepat untuk para gamer yang menginginkan kualitas suara jernih, bass kuat, dan tampilan keren dengan efek RGB LED.',
        category: 'Accessories',
      ),
      Product(
        prodid: 'P08',
        name: 'Rexus Xierra G23 Mouse Gaming Wired Macro Software',
        brand: 'REXUS',
        price: 125000,
        img: 'images/Rexus Xierra G23.jpg',
        desc:
        'Mouse Gaming Rexus Xierra G23 hadir untuk melengkapi jajaran mouse Rexus seri G.',
        category: 'Mouse',
      ),
    ];
    for (var product in initialProducts) {
      await productBox.put(product.prodid, product);
    }
  }

  // EKSPEDISI
  if (expeditionBox.isEmpty) {
    final expeditions = [
      Expedition(
        id: 'JNE_REG',
        name: 'JNE',
        service: 'REG',
        cost: 15000,
        etd: '2-3 hari',
      ),
      Expedition(
        id: 'Ninja Xpress',
        name: 'Ninja',
        service: 'Express',
        cost: 25000,
        etd: '1 hari',
      ),
      Expedition(
        id: 'JNT',
        name: 'J&T Express',
        service: 'JNE',
        cost: 14000,
        etd: '2-4 hari',
      ),
      Expedition(
        id: 'SICEPAT',
        name: 'SiCepat',
        service: 'REG',
        cost: 13000,
        etd: '2-3 hari',
      ),
      Expedition(
        id: 'GOSEND',
        name: 'GoSend',
        service: 'Instant',
        cost: 30000,
        etd: '2-3 jam',
      ),
      Expedition(
        id: 'ANTERAJA',
        name: 'AnterAja',
        service: 'REG',
        cost: 12000,
        etd: '3-5 hari',
      ),
    ];
    for (var exp in expeditions) {
      await expeditionBox.put(exp.id, exp);
    }
  }

  // VOUCHER
  if (voucherBox.isEmpty) {
    final vouchers = [
      Voucher(
        code: 'HEMAT50K',
        description: 'Diskon Rp 50.000 min. belanja Rp 300.000',
        isPercentage: false,
        discountValue: 50000,
        minSpend: 300000,
        validUntil: DateTime.now().add(const Duration(days: 5)),
      ),
      Voucher(
        code: 'NEWUSER',
        description: 'Diskon 15% maks Rp 75.000',
        isPercentage: true,
        discountValue: 15,
        maxDiscount: 75000,
        minSpend: 50000,
        validUntil: DateTime.now().add(const Duration(days: 5)),
      ),
      Voucher(
        code: 'DISKON10',
        description: 'Diskon 10% maks Rp 100.000',
        isPercentage: true,
        discountValue: 10,
        maxDiscount: 100000,
        minSpend: 100000,
        validUntil: DateTime.now().add(const Duration(days: 5)),
      ),
      Voucher(
        code: 'GRATIS20K',
        description: 'Diskon Rp 20.000 min. belanja Rp 150.000',
        isPercentage: false,
        discountValue: 20000,
        minSpend: 150000,
        validUntil: DateTime.now().add(const Duration(days: 5)),
      ),
      Voucher(
        code: 'XPRESS',
        description: 'Diskon 20% maks Rp 200.000',
        isPercentage: true,
        discountValue: 20,
        maxDiscount: 40000,
        minSpend: 200000,
        validUntil: DateTime.now().add(const Duration(days: 5)),
      ),
    ];
    for (var v in vouchers) {
      await voucherBox.put(v.code, v);
    }
  }

  runApp(const MyApp());
}

// ROOT APP
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: appIsDarkMode,
      builder: (context, isDarkMode, child) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          themeMode: isDarkMode ? ThemeMode.dark : ThemeMode.light,
          theme: ThemeData(
            colorScheme: ColorScheme.fromSeed(
              seedColor: Colors.blue,
              brightness: Brightness.light,
            ),
            appBarTheme: const AppBarTheme(
              backgroundColor: Colors.blue,
              foregroundColor: Colors.white,
            ),
          ),
          darkTheme: ThemeData(
            colorScheme: ColorScheme.fromSeed(
              seedColor: Colors.blue,
              brightness: Brightness.dark,
            ),
            appBarTheme: const AppBarTheme(
              backgroundColor: Colors.blue,
              foregroundColor: Colors.white,
            ),
          ),
          home: const AuthGate(),
        );
      },
    );
  }
}

// AUTH GATE
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<String?>(
      valueListenable: currentAccountKey,
      builder: (context, key, _) {
        if (key == null || key.isEmpty) return const LoginScreen();
        return const MainScreen();
      },
    );
  }
}

// MAIN SCREEN
class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _curPage = 0;

  void _selectTab(int index) {
    setState(() => _curPage = index);
  }

  @override
  Widget build(BuildContext context) {
    final List<Widget> pages = [
      HomePage(onSelectTab: _selectTab),
      CartPage(onShopNowPressed: () => _selectTab(0)),
      WishlistPage(onExplorePressed: () => _selectTab(0)),
      ProfilePage(onSelectTab: _selectTab),
    ];

    return ValueListenableBuilder<bool>(
      valueListenable: appIsDarkMode,
      builder: (context, isDarkMode, child) {
        return Scaffold(
          appBar: AppBar(
            title: const Row(
              children: [
                Icon(Icons.shopping_cart_checkout, size: 40),
                SizedBox(width: 5),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'NUVORA',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 25,
                        ),
                      ),
                      Text(
                        'Temukan produk dengan mudah dalam harga murah',
                        style: TextStyle(fontSize: 10),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            actions: [
              IconButton(
                tooltip: 'Search for items',
                icon: const Icon(Icons.search),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (context) => const Search()),
                  );
                },
              ),
            ],
          ),
          body: pages[_curPage],
          bottomNavigationBar: BottomNavigationBar(
            currentIndex: _curPage,
            onTap: _selectTab,
            type: BottomNavigationBarType.fixed,
            backgroundColor: isDarkMode ? const Color.fromARGB(255, 30, 40, 50) : Colors.white,
            selectedItemColor: Colors.blue,
            unselectedItemColor: isDarkMode ? Colors.blueGrey.shade700 : Colors.grey.shade700,
            items: const [
              BottomNavigationBarItem(
                icon: Icon(Icons.home),
                label: 'Home',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.shopping_cart),
                label: 'Keranjang',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.favorite),
                label: 'Wishlist',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.person),
                label: 'Profile',
              ),
            ],
          ),
        );
      },
    );
  }
}