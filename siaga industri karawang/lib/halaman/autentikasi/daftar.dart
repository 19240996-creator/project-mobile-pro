import 'package:flutter/material.dart';
import '../../data_model/pengguna.dart';
import '../../repositori/repositori_autentikasi.dart';

class RegisterForm extends StatefulWidget {
  const RegisterForm({super.key, required this.onSuccess, required this.onSwitchMode});

  final ValueChanged<SessionUser> onSuccess;
  final VoidCallback onSwitchMode;

  @override
  State<RegisterForm> createState() => _RegisterFormState();
}

class _RegisterFormState extends State<RegisterForm> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController = TextEditingController();
  String _role = 'SMK';
  bool _showPassword = false;
  bool _showConfirmPassword = false;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final String? error = AuthRepository.register(
      name: _nameController.text,
      email: _emailController.text,
      password: _passwordController.text,
      role: _role,
    );

    if (error != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error)),
      );
      return;
    }

    widget.onSuccess(
      SessionUser(
        name: _nameController.text.trim(),
        email: _emailController.text.trim(),
        role: _role,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            'Buat akun baru',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: const Color(0xFF10243E),
                ),
          ),
          const SizedBox(height: 6),
          Text(
            'Daftar untuk menyimpan profil dan lanjut melamar peluang Karawang.',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: const Color(0xFF5A6B85),
                ),
          ),
          const SizedBox(height: 18),
          TextFormField(
            controller: _nameController,
            decoration: const InputDecoration(
              labelText: 'Nama lengkap',
              prefixIcon: Icon(Icons.person_rounded),
            ),
            validator: (String? value) {
              if (value == null || value.trim().length < 3) {
                return 'Nama minimal 3 karakter';
              }
              return null;
            },
          ),
          const SizedBox(height: 14),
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
          DropdownButtonFormField<String>(
            value: _role,
            decoration: const InputDecoration(
              labelText: 'Status',
              prefixIcon: Icon(Icons.badge_rounded),
            ),
            items: const <DropdownMenuItem<String>>[
              DropdownMenuItem<String>(value: 'SMK', child: Text('SMK')),
              DropdownMenuItem<String>(value: 'Mahasiswa', child: Text('Mahasiswa')),
            ],
            onChanged: (String? value) {
              if (value != null) {
                setState(() {
                  _role = value;
                });
              }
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
          const SizedBox(height: 14),
          TextFormField(
            controller: _confirmPasswordController,
            obscureText: !_showConfirmPassword,
            decoration: InputDecoration(
              labelText: 'Konfirmasi kata sandi',
              prefixIcon: const Icon(Icons.lock_reset_rounded),
              suffixIcon: IconButton(
                onPressed: () {
                  setState(() {
                    _showConfirmPassword = !_showConfirmPassword;
                  });
                },
                icon: Icon(
                  _showConfirmPassword ? Icons.visibility_rounded : Icons.visibility_off_rounded,
                ),
                tooltip: _showConfirmPassword ? 'Sembunyikan kata sandi' : 'Tampilkan kata sandi',
              ),
            ),
            validator: (String? value) {
              if (value != _passwordController.text) {
                return 'Kata sandi belum sama';
              }
              return null;
            },
          ),
          const SizedBox(height: 18),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              key: const ValueKey<String>('register-submit'),
              onPressed: _submit,
              child: const Text('Daftar'),
            ),
          ),
          const SizedBox(height: 10),
          TextButton(
            onPressed: widget.onSwitchMode,
            child: const Text('Sudah punya akun? Masuk sekarang'),
          ),
        ],
      ),
    );
  }
}
