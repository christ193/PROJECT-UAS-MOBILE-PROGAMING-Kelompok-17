import 'package:flutter/material.dart';

// ValueNotifier untuk menyimpan key akun yang sedang login
final ValueNotifier<String?> currentAccountKey = ValueNotifier<String?>(null);

// (Opsional) Fungsi logout
void logout() {
  currentAccountKey.value = null;
}