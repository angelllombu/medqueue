import '../data/session.dart';
import '../models/appointment.dart';
import 'api_service.dart';
import 'app_exception.dart';

class AppointmentService {
  final Session session;
  final ApiService api = ApiService();
  AppointmentService(this.session);

  Future<Map<String, dynamic>> create(int scheduleId) async {
    requirePatient(session);
    final data = await api.post(
      'appointments/create.php',
      token: session.token,
      body: {'schedule_id': scheduleId},
    );
    return Map<String, dynamic>.from(data as Map);
  }

  Future<void> cancel(int appointmentId) async {
    requireLogin(session);
    await api.post(
      'appointments/cancel.php',
      token: session.token,
      body: {'appointment_id': appointmentId},
    );
  }

  Future<List<Appointment>> read(
      {String? date, int? doctorId, int? patientId}) async {
    final me = requireLogin(session);
    final params = <String, String>{};
    if (me.isAdmin) {
      if (date != null && date.isNotEmpty) params['date'] = date;
      if (doctorId != null) params['doctor_id'] = doctorId.toString();
      if (patientId != null) params['patient_id'] = patientId.toString();
    }
    final query = params.isEmpty
        ? ''
        : '?${params.entries.map((e) => '${Uri.encodeQueryComponent(e.key)}=${Uri.encodeQueryComponent(e.value)}').join('&')}';
    final data = await api.get('appointments/read.php$query', token: session.token);
    return (data as List)
        .map((e) => Appointment.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
  }
}
