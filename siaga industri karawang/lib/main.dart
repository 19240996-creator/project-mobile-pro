import 'package:device_preview_plus/device_preview_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'data_model/pengguna.dart';
import 'halaman/autentikasi/halaman_autentikasi.dart';
import 'halaman/admin/halaman_admin.dart';
import 'halaman/peserta/halaman_peserta.dart';

void main() {
  runApp(
    DevicePreview(
      enabled: !kReleaseMode,
      builder: (context) => const MagentaApp(),
    ),
  );
}

class MagentaApp extends StatelessWidget {
  const MagentaApp({super.key});

  @override
  Widget build(BuildContext context) {
    final baseColorScheme = ColorScheme.fromSeed(
      seedColor: const Color(0xFF0F766E),
      brightness: Brightness.light,
    );

    return MaterialApp(
      locale: DevicePreview.locale(context),
      builder: DevicePreview.appBuilder,
      debugShowCheckedModeBanner: false,
      title: 'SIAGA INDUSTRI KARAWANG',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: baseColorScheme,
        scaffoldBackgroundColor: const Color(0xFFF5F7FB),
      ),
      home: const AuthGate(),
    );
  }
}

class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  SessionUser? _currentUser;

  void _handleAuthenticated(SessionUser user) {
    setState(() {
      _currentUser = user;
    });
  }

  void _handleLogout() {
    setState(() {
      _currentUser = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_currentUser == null) {
      return AuthScreen(onAuthenticated: _handleAuthenticated);
    }

    if (_currentUser!.role == 'Admin') {
      return AdminDashboardPage(
        currentUser: _currentUser!,
        onLogout: _handleLogout,
      );
    }

    return InternshipHomePage(
      currentUser: _currentUser,
      onLogout: _handleLogout,
    );
  }
}
