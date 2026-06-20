import 'package:flutter/material.dart';
import '../../data_model/pengguna.dart';
import '../../repositori/repositori_autentikasi.dart';

class LoginForm extends StatefulWidget {
  const LoginForm({super.key, required this.onSuccess, required this.onSwitchMode});

  final ValueChanged<SessionUser> onSuccess;
  final VoidCallback onSwitchMode;

  @override
  State<LoginForm> createState() => _LoginFormState();
}

class _LoginFormState extends State<LoginForm> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _emailController = TextEditingController(text: 'demo@karawang.id');
  final TextEditingController _passwordController = TextEditingController(text: 'karawang123');
  bool _showPassword = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final SessionUser? user = AuthRepository.login(
      email: _emailController.text,
      password: _passwordController.text,
    );

    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Email atau kata sandi salah.')),
      );
      return;
    }

    widget.onSuccess(user);
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            'Masuk ke akunmu',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: const Color(0xFF10243E),
                ),
          ),
          const SizedBox(height: 6),
          Text(
            'Gunakan email yang sudah terdaftar untuk lanjut mencari peluang.',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: const Color(0xFF5A6B85),
                ),
          ),
          const SizedBox(height: 18),
          TextFormField(
            controller: _emailController,
            keyboardType: TextInputType.emailAddress,
            decoration: const InputDecoration(
              labelText: 'Email',
              prefixIcon: Icon(Icons.alternate_email_rounded),
            ),
            validator: (String? value) {
              if (value == null || value.trim().isEmpty) {
                return 'Email wajib diisi';
              }
              if (!value.contains('@')) {
                return 'Format email tidak valid';
              }
              return null;
            },
          ),
          const SizedBox(height: 14),
          TextFormField(
            controller: _passwordController,
            obscureText: !_showPassword,
            decoration: InputDecoration(
              labelText: 'Kata sandi',
              prefixIcon: const Icon(Icons.lock_rounded),
              suffixIcon: IconButton(
                onPressed: () {
                  setState(() {
                    _showPassword = !_showPassword;
                  });
                },
                icon: Icon(
                  _showPassword ? Icons.visibility_rounded : Icons.visibility_off_rounded,
                ),
                tooltip: _showPassword ? 'Sembunyikan kata sandi' : 'Tampilkan kata sandi',
              ),
            ),
            validator: (String? value) {
              if (value == null || value.length < 6) {
                return 'Minimal 6 karakter';
              }
              return null;
            },
          ),
          const SizedBox(height: 18),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              key: const ValueKey<String>('login-submit'),
              onPressed: _submit,
              child: const Text('Masuk'),
            ),
          ),
          const SizedBox(height: 10),
          TextButton(
            onPressed: widget.onSwitchMode,
            child: const Text('Belum punya akun? Daftar sekarang'),
          ),
        ],
      ),
    );
  }
}
