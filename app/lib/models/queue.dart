import '../core/format.dart';

class QueueTicket {
  final int appointmentId;
  final String queueNumber;
  final String status;
  final String appointmentStatus;
  final String? nowServing;
  final int peopleAhead;
  final String doctorName;
  final String specialization;
  final String date;
  final String time;

  QueueTicket({
    required this.appointmentId,
    required this.queueNumber,
    required this.status,
    required this.appointmentStatus,
    required this.nowServing,
    required this.peopleAhead,
    required this.doctorName,
    required this.specialization,
    required this.date,
    required this.time,
  });

  String get displayStatus =>
      appointmentStatus == 'cancelled' ? 'cancelled' : status;

  factory QueueTicket.fromJson(Map<String, dynamic> j) => QueueTicket(
    appointmentId: toInt(j['appointment_id']),
    queueNumber: j['queue_number']?.toString() ?? '-',
    status: j['status']?.toString() ?? 'waiting',
    appointmentStatus: j['appointment_status']?.toString() ?? 'booked',
    nowServing: j['now_serving']?.toString(),
    peopleAhead: toInt(j['people_ahead']),
    doctorName: j['doctor_name']?.toString() ?? '-',
    specialization: j['specialization']?.toString() ?? '-',
    date: j['date']?.toString() ?? '',
    time: j['time']?.toString() ?? '',
  );
}
