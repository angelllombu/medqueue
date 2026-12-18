import '../core/format.dart';

class Patient {
  final int id;
  final String name;
  final String phone;
  final bool hasAccount;
  final int totalVisits;

  Patient({
    required this.id,
    required this.name,
    required this.phone,
    required this.hasAccount,
    required this.totalVisits,
  });

  factory Patient.fromJson(Map<String, dynamic> j) => Patient(
        id: toInt(j['id']),
        name: j['name'],
        phone: j['phone'] ?? '',
        hasAccount: j['user_id'] != null,
        totalVisits: toInt(j['total_visits']),
      );
}
