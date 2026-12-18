import '../core/format.dart';

class Schedule {
  final int id;
  final int doctorId;
  final String doctorName;
  final String specialization;
  final String date;
  final String time;
  final int quota;
  final int remaining;

  Schedule({
    required this.id,
    required this.doctorId,
    required this.doctorName,
    required this.specialization,
    required this.date,
    required this.time,
    required this.quota,
    required this.remaining,
  });

  factory Schedule.fromJson(Map<String, dynamic> j) => Schedule(
        id: toInt(j['id']),
        doctorId: toInt(j['doctor_id']),
        doctorName: j['doctor_name'],
        specialization: j['specialization'],
        date: j['date'],
        time: j['time'],
        quota: toInt(j['quota']),
        remaining: toInt(j['remaining']),
      );
}
