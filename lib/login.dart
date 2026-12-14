import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'component/account.dart';
import 'component/session.dart';
import 'register.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  // STATE INPUT
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isObscured = true;

  // LIFECYCLE
  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  // HANDLER LOGIN
  void _login() {
    final email = _emailController.text.trim();
    final password = _passwordController.text;

    if (email.isEmpty || password.isEmpty) {
      _showError('Email dan password harus diisi.');
      return;
    }

    final accountBox = Hive.box<Account>('accounts');
    final key = email.toLowerCase();
    final account = accountBox.get(key);

    if (account == null || account.password != password) {
      _showError('Email atau password salah.');
      return;
    }

    currentAccountKey.value = key;
  }

  // HANDLER ERROR
  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.red),
    );
  }

  // HANDLER NAVIGASI
  void _goToRegister() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const RegisterScreen()),
    );
  }

  // BUILD
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildHeader(),
              const SizedBox(height: 32),
              _buildEmailField(),
              const SizedBox(height: 16),
              _buildPasswordField(),
              const SizedBox(height: 24),
              _buildLoginButton(),
              const SizedBox(height: 16),
              _buildRegisterRow(),
            ],
          ),
        ),
      ),
    );
  }

  // WIDGET: HEADER
  Widget _buildHeader() {
    return const Column(
      children: [
        Icon(Icons.shopping_cart_checkout, size: 80, color: Colors.blue),
        SizedBox(height: 16),
        Text(
          'NUVORA',
          style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
        ),
        SizedBox(height: 8),
        Text('Masuk untuk mulai belanja',
            style: TextStyle(color: Colors.grey)),
      ],
    );
  }

  // WIDGET: INPUT EMAIL
  Widget _buildEmailField() {
    return TextField(
      controller: _emailController,
      keyboardType: TextInputType.emailAddress,
      decoration: const InputDecoration(
        labelText: 'Email',
        prefixIcon: Icon(Icons.email),
        border: OutlineInputBorder(),
      ),
    );
  }

  // WIDGET: INPUT PASSWORD
  Widget _buildPasswordField() {
    return TextField(
      controller: _passwordController,
      obscureText: _isObscured,
      decoration: InputDecoration(
        labelText: 'Password',
        prefixIcon: const Icon(Icons.lock),
        border: const OutlineInputBorder(),
        suffixIcon: IconButton(
          icon: Icon(
            _isObscured ? Icons.visibility_off : Icons.visibility,
          ),
          onPressed: () {
            setState(() => _isObscured = !_isObscured);
          },
        ),
      ),
    );
  }

  // WIDGET: TOMBOL MASUK
  Widget _buildLoginButton() {
    return SizedBox(
      width: double.infinity,
      height: 50,
      child: ElevatedButton(
        onPressed: _login,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.blue,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),
        child: const Text('Masuk', style: TextStyle(fontSize: 16)),
      ),
    );
  }

  // WIDGET: LINK DAFTAR
  Widget _buildRegisterRow() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Text('Belum punya akun? '),
        TextButton(
          onPressed: _goToRegister,
          child: const Text('Daftar'),
        ),
      ],
    );
  }
}