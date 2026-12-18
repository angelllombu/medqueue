import '../data/session.dart';
import '../models/user.dart';

// Pesan error yang aman ditampilkan langsung ke pengguna
class AppException implements Exception {
  final String message;
  AppException(this.message);

  @override
  String toString() => message;
}

// Pemeriksaan role dilakukan di sini (sama seperti requireLogin/requireAdmin di PHP)
User requireLogin(Session s) {
  final u = s.user;
  if (u == null) throw AppException('Belum login.');
  return u;
}

User requireAdmin(Session s) {
  final u = requireLogin(s);
  if (!u.isAdmin) throw AppException('Akses ditolak. Hanya admin.');
  return u;
}

User requirePatient(Session s) {
  final u = requireLogin(s);
  if (u.isAdmin) throw AppException('Akses ditolak. Hanya pasien.');
  return u;
}
