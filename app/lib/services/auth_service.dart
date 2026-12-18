import '../data/session.dart';
import '../models/user.dart';
import 'api_service.dart';
import 'app_exception.dart';

final _phoneRule = RegExp(r'^\+?[0-9]{8,15}$');

class AuthService {
  final Session session;
  final ApiService api = ApiService();

  AuthService(this.session);

  Future<User> login(String username, String password) async {
    if (username.isEmpty || password.isEmpty) {
      throw AppException('Username dan password wajib diisi.');
    }

    final data = await api.post(
      'auth/login.php',
      body: {'username': username, 'password': password},
    );

    final result = Map<String, dynamic>.from(data as Map);
    final userData = Map<String, dynamic>.from(result['user'] as Map);

    session.token = result['token']?.toString();
    session.patientId = result['patient_id'] == null
        ? null
        : int.tryParse(result['patient_id'].toString());

    userData['phone'] = result['phone'] ?? '';

    final user = User.fromJson(userData);
    session.user = user;

    return user;
  }

  Future<void> register(
    String name,
    String username,
    String password,
    String phone,
  ) async {
    if (name.trim().isEmpty || username.trim().isEmpty || password.isEmpty) {
      throw AppException('Nama, username, dan password wajib diisi.');
    }

    if (password.length < 6) {
      throw AppException('Password minimal 6 karakter.');
    }

    if (!RegExp(r'^[A-Za-z0-9_.]{3,50}$').hasMatch(username.trim())) {
      throw AppException(
        'Username 3-50 karakter: huruf, angka, titik, atau underscore.',
      );
    }

    if (phone.isNotEmpty && !_phoneRule.hasMatch(phone)) {
      throw AppException('Nomor HP tidak valid (8-15 angka).');
    }

    await api.post(
      'auth/register.php',
      body: {
        'name': name.trim(),
        'username': username.trim(),
        'password': password,
        'phone': phone.trim(),
      },
    );
  }

  Future<User> updateProfile(String name, String phone) async {
    requireLogin(session);

    if (session.token == null) {
      throw AppException('Sesi login tidak ditemukan. Silakan login ulang.');
    }

    if (name.trim().isEmpty) {
      throw AppException('Nama wajib diisi.');
    }

    if (phone.isNotEmpty && !_phoneRule.hasMatch(phone)) {
      throw AppException('Nomor HP tidak valid (8-15 angka).');
    }

    final data = await api.post(
      'auth/update_profile.php',
      token: session.token,
      body: {'name': name.trim(), 'phone': phone.trim()},
    );

    final userData = Map<String, dynamic>.from(data as Map);
    userData['phone'] ??= '';

    final user = User.fromJson(userData);
    session.user = user;

    return user;
  }

  Future<void> changePassword(String oldPassword, String newPassword) async {
    requireLogin(session);

    if (session.token == null) {
      throw AppException('Sesi login tidak ditemukan. Silakan login ulang.');
    }

    if (oldPassword.isEmpty || newPassword.isEmpty) {
      throw AppException('Password lama dan baru wajib diisi.');
    }

    if (newPassword.length < 6) {
      throw AppException('Password baru minimal 6 karakter.');
    }

    if (oldPassword == newPassword) {
      throw AppException('Password baru harus berbeda dari yang lama.');
    }

    await api.post(
      'auth/change_password.php',
      token: session.token,
      body: {'old_password': oldPassword, 'new_password': newPassword},
    );
  }
}
