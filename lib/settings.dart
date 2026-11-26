import 'package:flutter/material.dart';
import 'component/theme.dart';
import 'editprofile.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  // BUILD
  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: appIsDarkMode,
      builder: (context, isDark, _) {
        final bg = isDark
            ? const Color.fromARGB(255, 20, 28, 36)
            : const Color(0xFFF5F7FA);
        final cardColor = isDark
            ? const Color.fromARGB(255, 30, 40, 50)
            : Colors.white;
        final textColor = isDark ? Colors.white : Colors.black87;

        return Scaffold(
          backgroundColor: bg,
          appBar: AppBar(title: const Text('Pengaturan')),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _buildDarkModeToggle(isDark, cardColor, textColor),
              const SizedBox(height: 12),
              _buildMenuTile(
                cardColor: cardColor,
                textColor: textColor,
                icon: Icons.edit_outlined,
                iconColor: Colors.blue,
                title: 'Edit Profil',
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => const EditProfileScreen()),
                ),
              ),
              const SizedBox(height: 12),
              _buildInfoTile(cardColor, textColor),
            ],
          ),
        );
      },
    );
  }

  // WIDGET: TOGGLE DARK MODE
  Widget _buildDarkModeToggle(
      bool isDark, Color cardColor, Color textColor) {
    return Container(
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: SwitchListTile(
        value: isDark,
        onChanged: (v) => appIsDarkMode.value = v,
        secondary: Icon(
          isDark ? Icons.dark_mode : Icons.light_mode,
          color: Colors.blue,
        ),
        title: Text(
          'Mode Gelap',
          style: TextStyle(
            fontWeight: FontWeight.w600,
            color: textColor,
          ),
        ),
        subtitle: const Text('Aktifkan tampilan gelap'),
      ),
    );
  }

  // WIDGET: MENU TILE
  Widget _buildMenuTile({
    required Color cardColor,
    required Color textColor,
    required IconData icon,
    required Color iconColor,
    required String title,
    required VoidCallback onTap,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListTile(
        leading: Icon(icon, color: iconColor),
        title: Text(
          title,
          style: TextStyle(
            fontWeight: FontWeight.w600,
            color: textColor,
          ),
        ),
        trailing: const Icon(Icons.chevron_right, color: Colors.grey),
        onTap: onTap,
      ),
    );
  }

  // WIDGET: INFO VERSI
  Widget _buildInfoTile(Color cardColor, Color textColor) {
    return Container(
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListTile(
        leading: const Icon(Icons.info_outline, color: Colors.blue),
        title: Text(
          'Tentang Aplikasi',
          style: TextStyle(
            fontWeight: FontWeight.w600,
            color: textColor,
          ),
        ),
        subtitle: const Text('ASTRO E-Commerce v1.0.0'),
      ),
    );
  }
}