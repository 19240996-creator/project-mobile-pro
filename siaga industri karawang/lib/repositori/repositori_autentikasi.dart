import '../data_model/pengguna.dart';

class _AccountRecord {
  _AccountRecord({
    required this.name,
    required this.email,
    required this.password,
    required this.role,
    this.nik = '',
    this.alamatLengkap = '',
    this.noTelepon = '',
  });

  final String name;
  final String email;
  final String password;
  final String role;
  String nik;
  String alamatLengkap;
  String noTelepon;
}

class AuthRepository {
  AuthRepository._();

  static final Map<String, _AccountRecord> _accounts = <String, _AccountRecord>{
    'demo@karawang.id': _AccountRecord(
      name: 'Raka',
      email: 'demo@karawang.id',
      password: 'karawang123',
      role: 'Mahasiswa',
      nik: '3215012345678901',
      alamatLengkap: 'Jl. Ahmad Yani No. 12, Karawang Barat',
      noTelepon: '081234567890',
    ),
    'admin@karawang.id': _AccountRecord(
      name: 'Admin SIAGA INDUSTRI',
      email: 'admin@karawang.id',
      password: 'admin123',
      role: 'Admin',
    ),
  };

  static SessionUser? login({required String email, required String password}) {
    final String normalizedEmail = email.trim().toLowerCase();
    final _AccountRecord? account = _accounts[normalizedEmail];
    if (account == null || account.password != password) {
      return null;
    }

    return SessionUser(name: account.name, email: account.email, role: account.role);
  }

  static String? register({
    required String name,
    required String email,
    required String password,
    required String role,
  }) {
    final String normalizedEmail = email.trim().toLowerCase();
    if (_accounts.containsKey(normalizedEmail)) {
      return 'Email ini sudah terdaftar.';
    }

    _accounts[normalizedEmail] = _AccountRecord(
      name: name.trim(),
      email: normalizedEmail,
      password: password,
      role: role,
    );
    return null;
  }

  static Map<String, String>? getProfileDetails(String email) {
    final String normalizedEmail = email.trim().toLowerCase();
    final _AccountRecord? account = _accounts[normalizedEmail];
    if (account == null) return null;
    return <String, String>{
      'nik': account.nik,
      'alamatLengkap': account.alamatLengkap,
      'noTelepon': account.noTelepon,
    };
  }

  static void updateProfileDetails(
    String email, {
    required String nik,
    required String alamatLengkap,
    required String noTelepon,
  }) {
    final String normalizedEmail = email.trim().toLowerCase();
    final _AccountRecord? account = _accounts[normalizedEmail];
    if (account != null) {
      account.nik = nik;
      account.alamatLengkap = alamatLengkap;
      account.noTelepon = noTelepon;
    }
  }
}

