import '../core/format.dart';

class Appointment {
  final int id;
  final String patientName;
  final String doctorName;
  final String specialization;
  final String date;
  final String time;
  final String status; // booked, cancelled, done
  final String queueNumber;
  final String queueStatus; // waiting, called, done, skipped

  Appointment({
    required this.id,
    required this.patientName,
    required this.doctorName,
    required this.specialization,
    required this.date,
    required this.time,
    required this.status,
    required this.queueNumber,
    required this.queueStatus,
  });

  // Status yang paling berguna untuk ditampilkan
  String get displayStatus => status == 'booked' ? queueStatus : status;

  factory Appointment.fromJson(Map<String, dynamic> j) => Appointment(
        id: toInt(j['id']),
        patientName: j['patient_name'] ?? '',
        doctorName: j['doctor_name'],
        specialization: j['specialization'],
        date: j['date'],
        time: j['time'],
        status: j['status'],
        queueNumber: j['queue_number'] ?? '-',
        queueStatus: j['queue_status'] ?? 'waiting',
      );
}
