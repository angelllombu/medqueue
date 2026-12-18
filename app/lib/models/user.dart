import '../core/format.dart';

class User {
  final int id;
  final String name;
  final String username;
  final String role;
  final String phone;

  User({
    required this.id,
    required this.name,
    required this.username,
    required this.role,
    this.phone = '',
  });

  bool get isAdmin => role == 'admin';

  factory User.fromJson(Map<String, dynamic> j) => User(
        id: toInt(j['id']),
        name: j['name'] ?? '',
        username: j['username'] ?? '',
        role: j['role'] ?? 'patient',
        phone: j['phone'] ?? '',
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'username': username,
        'role': role,
        'phone': phone,
      };
}
