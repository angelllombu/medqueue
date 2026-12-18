import '../data/session.dart';
import 'api_service.dart';
import 'app_exception.dart';

class DashboardService {
  final Session session;
  final ApiService api = ApiService();
  DashboardService(this.session);

  Future<Map<String, dynamic>> stats() async {
    requireAdmin(session);
    final data = await api.get('dashboard/stats.php', token: session.token);
    return Map<String, dynamic>.from(data as Map);
  }
}
