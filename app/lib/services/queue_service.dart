import '../data/session.dart';
import '../models/queue.dart';
import 'api_service.dart';
import 'app_exception.dart';

class QueueService {
  final Session session;
  final ApiService api = ApiService();
  QueueService(this.session);

  Future<QueueTicket> read(int appointmentId) async {
    requireLogin(session);
    final data = await api.get(
      'queues/read.php?appointment_id=$appointmentId',
      token: session.token,
    );
    return QueueTicket.fromJson(Map<String, dynamic>.from(data as Map));
  }

  Future<void> updateStatus(int appointmentId, String status) async {
    requireAdmin(session);
    if (!['called', 'done', 'skipped'].contains(status)) {
      throw AppException('Status harus called, done, atau skipped.');
    }
    await api.post(
      'queues/update_status.php',
      token: session.token,
      body: {'appointment_id': appointmentId, 'status': status},
    );
  }
}
