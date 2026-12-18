import '../core/format.dart';

class Doctor {
  final int id;
  final String name;
  final String specialization;

  Doctor({required this.id, required this.name, required this.specialization});

  factory Doctor.fromJson(Map<String, dynamic> j) => Doctor(
        id: toInt(j['id']),
        name: j['name'],
        specialization: j['specialization'],
      );
}
