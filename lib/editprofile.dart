import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'component/account.dart';
import 'component/session.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  // STATE FORM
  final _formKey = GlobalKey<FormState>();
  final _userCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  bool _loaded = false;

  // LIFECYCLE: LOAD DATA
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_loaded) return;
    final box = Hive.box<Account>('accounts');
    final key = currentAccountKey.value ?? box.keys.first;
    final acc = box.get(key);
    if (acc != null) {
      _userCtrl.text = acc.username;
      _emailCtrl.text = acc.email;
      _passCtrl.text = acc.password;
    }
    _loaded = true;
  }

  // LIFECYCLE: DISPOSE
  @override
  void dispose() {
    _userCtrl.dispose();
    _emailCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  // HANDLER SIMPAN
  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    final box = Hive.box<Account>('accounts');
    final oldKey = currentAccountKey.value ?? box.keys.first;
    final acc = box.get(oldKey);
    if (acc == null) return;

    final newKey = _emailCtrl.text.trim().toLowerCase();

    if (newKey != oldKey && box.containsKey(newKey)) {
      if (!mounted) return;
      _showSnack('Email sudah dipakai akun lain', Colors.red);
      return;
    }

    acc.username = _userCtrl.text.trim();
    acc.email = _emailCtrl.text.trim();
    acc.password = _passCtrl.text;

    if (newKey != oldKey) {
      await box.delete(oldKey);
      await box.put(newKey, acc);
      currentAccountKey.value = newKey;
    } else {
      await acc.save();
    }

    if (!mounted) return;
    _showSnack('Profil berhasil diperbarui', Colors.green);
    Navigator.pop(context);
  }

  // HANDLER SNACKBAR
  void _showSnack(String msg, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: color),
    );
  }

  // BUILD
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Edit Profil')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              _buildUsernameField(),
              const SizedBox(height: 16),
              _buildEmailField(),
              const SizedBox(height: 16),
              _buildPasswordField(),
              const SizedBox(height: 24),
              _buildSaveButton(),
            ],
          ),
        ),
      ),
    );
  }

  // WIDGET: INPUT USERNAME
  Widget _buildUsernameField() {
    return TextFormField(
      controller: _userCtrl,
      decoration: InputDecoration(
        labelText: 'Username',
        prefixIcon: const Icon(Icons.person_outline),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
      validator: (v) => (v == null || v.trim().isEmpty)
          ? 'Username wajib diisi'
          : null,
    );
  }

  // WIDGET: INPUT EMAIL
  Widget _buildEmailField() {
    return TextFormField(
      controller: _emailCtrl,
      keyboardType: TextInputType.emailAddress,
      decoration: InputDecoration(
        labelText: 'Email',
        prefixIcon: const Icon(Icons.email_outlined),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
      validator: (v) {
        if (v == null || v.trim().isEmpty) return 'Email wajib diisi';
        if (!v.contains('@')) return 'Email tidak valid';
        return null;
      },
    );
  }

  // WIDGET: INPUT PASSWORD
  Widget _buildPasswordField() {
    return TextFormField(
      controller: _passCtrl,
      obscureText: true,
      decoration: InputDecoration(
        labelText: 'Password',
        prefixIcon: const Icon(Icons.lock_outline),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
      validator: (v) =>
      (v == null || v.length < 6) ? 'Minimal 6 karakter' : null,
    );
  }

  // WIDGET: TOMBOL SIMPAN
  Widget _buildSaveButton() {
    return SizedBox(
      width: double.infinity,
      height: 50,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF2196F3),
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        onPressed: _save,
        child: const Text(
          'Simpan Perubahan',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}