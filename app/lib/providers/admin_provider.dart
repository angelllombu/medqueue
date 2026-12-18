import '../data/session.dart';
import '../services/appointment_service.dart';
import '../services/dashboard_service.dart';
import '../services/doctor_service.dart';
import '../services/patient_service.dart';
import '../services/queue_service.dart';
import '../services/schedule_service.dart';

// Satu pintu untuk semua layar admin
class AdminProvider {
  final DoctorService doctors;
  final ScheduleService schedules;
  final PatientService patients;
  final AppointmentService appointments;
  final QueueService queues;
  final DashboardService dashboard;

  AdminProvider(Session session)
      : doctors = DoctorService(session),
        schedules = ScheduleService(session),
        patients = PatientService(session),
        appointments = AppointmentService(session),
        queues = QueueService(session),
        dashboard = DashboardService(session);
}
