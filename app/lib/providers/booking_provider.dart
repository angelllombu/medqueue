import 'package:flutter/foundation.dart';

import '../data/session.dart';
import '../models/appointment.dart';
import '../models/schedule.dart';
import '../services/appointment_service.dart';
import '../services/schedule_service.dart';

class BookingProvider extends ChangeNotifier {
  final ScheduleService scheduleService;
  final AppointmentService appointmentService;

  BookingProvider(Session session)
      : scheduleService = ScheduleService(session),
        appointmentService = AppointmentService(session);

  Future<List<Schedule>> schedules() => scheduleService.upcoming();

  Future<List<Appointment>> myAppointments() => appointmentService.read();

  Future<Map<String, dynamic>> book(int scheduleId) =>
      appointmentService.create(scheduleId);

  Future<void> cancel(int appointmentId) =>
      appointmentService.cancel(appointmentId);
}
