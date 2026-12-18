import '../core/format.dart';
import '../data/session.dart';
import '../models/schedule.dart';
import 'api_service.dart';
import 'app_exception.dart';

class ScheduleService {
  final Session session;
  final ApiService api = ApiService();
  ScheduleService(this.session);

  Future<List<Schedule>> upcoming() async {
    requireLogin(session);
    final data = await api.get('schedules/read.php', token: session.token);
    return (data as List)
        .map((e) => Schedule.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  Future<void> save(
      int? id, int doctorId, String date, String time, int quota) async {
    requireAdmin(session);
    final parsed = DateTime.tryParse(date);
    if (parsed == null || apiDate(parsed) != date) {
      throw AppException('Tanggal tidak valid (format YYYY-MM-DD).');
    }
    if (!RegExp(r'^([01]\d|2[0-3]):[0-5]\d$').hasMatch(time)) {
      throw AppException('Jam tidak valid (format HH:MM).');
    }
    if (quota < 1 || quota > 100) {
      throw AppException('Kuota harus 1 sampai 100.');
    }
    await api.post(
      id == null ? 'schedules/create.php' : 'schedules/update.php',
      token: session.token,
      body: {
        if (id != null) 'id': id,
        'doctor_id': doctorId,
        'date': date,
        'time': time,
        'quota': quota,
      },
    );
  }

  Future<void> delete(int id) async {
    requireAdmin(session);
    await api.post(
      'schedules/delete.php',
      token: session.token,
      body: {'id': id},
    );
  }
}
