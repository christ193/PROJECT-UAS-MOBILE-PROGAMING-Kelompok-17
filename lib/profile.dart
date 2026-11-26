import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/intl.dart';

import 'admin_dashboard.dart';
import 'api_demo_screen.dart';
import 'component/account.dart';
import 'component/session.dart';
import 'component/theme.dart';
import 'filter_screen.dart';
import 'order_history.dart';
import 'register.dart';
import 'saldo_screen.dart';
import 'settings.dart';

class ProfilePage extends StatelessWidget {
  final Function(int)? onSelectTab;

  const ProfilePage({super.key, this.onSelectTab});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: appIsDarkMode,
      builder: (context, isDarkMode, _) {
        final backgroundColor = isDarkMode
            ? const Color.fromARGB(255, 20, 28, 36)
            : const Color(0xFFF5F7FA);
        final cardColor = isDarkMode
            ? const Color.fromARGB(255, 30, 40, 50)
            : Colors.white;
        final textColor = isDarkMode ? Colors.white : Colors.black87;
        final subTextColor = isDarkMode ? Colors.white70 : Colors.black45;

        return ValueListenableBuilder<String?>(
          valueListenable: currentAccountKey,
          builder: (context, activeKey, _) {
            return ValueListenableBuilder<Box<Account>>(
              valueListenable: Hive.box<Account>('accounts').listenable(),
              builder: (context, accountBox, _) {
                final currentAccount = accountBox.isEmpty
                    ? null
                    : (accountBox.get(activeKey) ?? accountBox.values.first);

                final displayName = currentAccount?.username ?? 'Pengguna';
                final displayEmail = currentAccount?.email ?? '-';
                final wishlistCount =
                    currentAccount?.wishlistProductIds.length ?? 0;

                return Scaffold(
                  backgroundColor: backgroundColor,
                  body: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16.0, vertical: 24.0),
                    child: Column(
                      children: [
                        _buildProfileHeader(
                            displayName, displayEmail, textColor, subTextColor),
                        const SizedBox(height: 16),
                        _buildActionButtons(context, accountBox, isDarkMode),
                        const SizedBox(height: 28),
                        ..._buildMenuList(
                          context: context,
                          currentAccount: currentAccount,
                          wishlistCount: wishlistCount,
                          cardColor: cardColor,
                          textColor: textColor,
                          isDarkMode: isDarkMode,
                        ),
                        const SizedBox(height: 12),
                        _buildSignOutButton(context),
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

  // HEADER PROFIL 
  Widget _buildProfileHeader(
      String name, String email, Color textColor, Color subTextColor) {
    return Column(
      children: [
        const CircleAvatar(
          radius: 50,
          backgroundColor: Color(0xFF673AB7),
          child: Icon(Icons.person, size: 55, color: Colors.white),
        ),
        const SizedBox(height: 16),
        Text(name,
            style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: textColor)),
        const SizedBox(height: 4),
        Text(email, style: TextStyle(fontSize: 14, color: subTextColor)),
      ],
    );
  }

  // TOMBOL AKSI AKUN 
  Widget _buildActionButtons(
      BuildContext context, Box<Account> accountBox, bool isDarkMode) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        OutlinedButton.icon(
          onPressed: () =>
              _showSwitchAccountSheet(context, accountBox, isDarkMode),
          icon: const Icon(Icons.swap_horiz, size: 18),
          label: const Text('Ganti Akun'),
          style: OutlinedButton.styleFrom(
            foregroundColor:
            isDarkMode ? Colors.white : Colors.blue.shade700,
          ),
        ),
        const SizedBox(width: 10),
        OutlinedButton.icon(
          onPressed: () {
            Navigator.push(context,
                MaterialPageRoute(builder: (_) => const RegisterScreen()));
          },
          icon: const Icon(Icons.person_add_alt_1, size: 18),
          label: const Text('Tambah Akun'),
          style: OutlinedButton.styleFrom(
            foregroundColor:
            isDarkMode ? Colors.white : Colors.blue.shade700,
          ),
        ),
      ],
    );
  }

  // DAFTAR MENU 
  List<Widget> _buildMenuList({
    required BuildContext context,
    required Account? currentAccount,
    required int wishlistCount,
    required Color cardColor,
    required Color textColor,
    required bool isDarkMode,
  }) {
    final bool isAdmin = currentAccount?.isAdmin ?? false;

    return [
      _buildMenuTile(
        context: context,
        icon: Icons.shopping_cart_outlined,
        iconColor: Colors.blue,
        title: 'Keranjang saya',
        cardColor: cardColor,
        textColor: textColor,
        onTap: () => onSelectTab?.call(1),
      ),
      const SizedBox(height: 12),
      _buildMenuTile(
        context: context,
        icon: Icons.favorite_border,
        iconColor: Colors.redAccent,
        title: 'Wishlist ($wishlistCount)',
        cardColor: cardColor,
        textColor: textColor,
        onTap: () => onSelectTab?.call(2),
      ),
      const SizedBox(height: 12),
      _buildMenuTile(
        context: context,
        icon: Icons.account_balance_wallet,
        iconColor: Colors.blue,
        title:
        'Saldo Saya: Rp ${NumberFormat('#,###', 'id_ID').format(currentAccount?.saldo ?? 0)}',
        cardColor: cardColor,
        textColor: textColor,
        onTap: () => Navigator.push(
            context, MaterialPageRoute(builder: (_) => const SaldoScreen())),
      ),
      const SizedBox(height: 12),
      _buildMenuTile(
        context: context,
        icon: Icons.receipt_long,
        iconColor: Colors.orange,
        title: 'Riwayat Pesanan',
        cardColor: cardColor,
        textColor: textColor,
        onTap: () => Navigator.push(context,
            MaterialPageRoute(builder: (_) => const OrderHistoryScreen())),
      ),
      const SizedBox(height: 12),
      _buildMenuTile(
        context: context,
        icon: Icons.filter_alt_outlined,
        iconColor: Colors.purple,
        title: 'Filter Produk',
        cardColor: cardColor,
        textColor: textColor,
        onTap: () => Navigator.push(context,
            MaterialPageRoute(builder: (_) => const FilterScreen())),
      ),
      const SizedBox(height: 12),
      _buildMenuTile(
        context: context,
        icon: Icons.cloud_download_outlined,
        iconColor: Colors.teal,
        title: 'Data dari Internet (API)',
        cardColor: cardColor,
        textColor: textColor,
        onTap: () => Navigator.push(context,
            MaterialPageRoute(builder: (_) => const ApiDemoScreen())),
      ),
      // MENU ADMIN: hanya akan muncul jika akun yang akun yang terdaftar
      if (isAdmin) ...[
        const SizedBox(height: 12),
        _buildMenuTile(
          context: context,
          icon: Icons.admin_panel_settings_outlined,
          iconColor: Colors.indigo,
          title: 'Admin Dashboard',
          cardColor: cardColor,
          textColor: textColor,
          onTap: () => Navigator.push(context,
              MaterialPageRoute(builder: (_) => const AdminDashboardScreen())),
        ),
      ],
      const SizedBox(height: 12),
      _buildMenuTile(
        context: context,
        icon: Icons.settings,
        iconColor: Colors.blue,
        title: 'Settings',
        cardColor: cardColor,
        textColor: textColor,
        onTap: () => Navigator.push(
            context, MaterialPageRoute(builder: (_) => const SettingsScreen())),
      ),
    ];
  }

  // MENU TILE 
  Widget _buildMenuTile({
    required BuildContext context,
    required IconData icon,
    required Color iconColor,
    required String title,
    required Color cardColor,
    required Color textColor,
    required VoidCallback onTap,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(12),
        boxShadow: const [
          BoxShadow(color: Colors.black12, blurRadius: 4, offset: Offset(0, 1))
        ],
      ),
      child: ListTile(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        leading: Icon(icon, color: iconColor, size: 24),
        title: Text(title,
            style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: textColor)),
        trailing:
        Icon(Icons.chevron_right, color: Colors.grey.shade400, size: 24),
        onTap: onTap,
      ),
    );
  }

  // TOMBOL SIGN OUT 
  Widget _buildSignOutButton(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.redAccent,
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12)),
          padding: const EdgeInsets.symmetric(horizontal: 16),
        ),
        onPressed: () => _showSignOutDialog(context),
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(children: [
              Icon(Icons.logout, size: 24),
              SizedBox(width: 12),
              Text('Sign Out',
                  style:
                  TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            ]),
            Icon(Icons.chevron_right, size: 24),
          ],
        ),
      ),
    );
  }

  // DIALOG SIGN OUT 
  void _showSignOutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Sign Out'),
        content: const Text('Apakah Anda yakin ingin keluar dari akun ini?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Batal')),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              logout();
              Navigator.of(context, rootNavigator: true)
                  .popUntil((route) => route.isFirst);
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Sign Out',
                style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  // BOTTOM SHEET GANTI AKUN 
  void _showSwitchAccountSheet(
      BuildContext context, Box<Account> accountBox, bool isDarkMode) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Ganti Akun',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              Flexible(
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: accountBox.length,
                  itemBuilder: (context, index) {
                    final acc = accountBox.getAt(index) as Account;
                    final isActive = acc.email.toLowerCase() ==
                        currentAccountKey.value?.toLowerCase();

                    return ListTile(
                      leading: CircleAvatar(
                        backgroundColor:
                        isActive ? Colors.blue : Colors.grey,
                        child:
                        const Icon(Icons.person, color: Colors.white),
                      ),
                      title: Text(
                        acc.username,
                        style:
                        const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      subtitle: Text(acc.email),
                      trailing: isActive
                          ? const Icon(Icons.check_circle,
                          color: Colors.green)
                          : null,
                      onTap: () {
                        currentAccountKey.value = acc.email.toLowerCase();
                        Navigator.pop(context);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                                'Berhasil beralih ke akun: ${acc.username}'),
                            backgroundColor: Colors.green,
                            duration: const Duration(seconds: 2),
                          ),
                        );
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
}