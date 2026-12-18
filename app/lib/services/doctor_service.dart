import '../data/session.dart';
import '../models/doctor.dart';
import 'api_service.dart';
import 'app_exception.dart';

class DoctorService {
  final Session session;
  final ApiService api = ApiService();
  DoctorService(this.session);

  Future<List<Doctor>> read() async {
    requireLogin(session);
    final data = await api.get('doctors/read.php', token: session.token);
    return (data as List)
        .map((e) => Doctor.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  Future<void> save(int? id, String name, String specialization) async {
    requireAdmin(session);
    final cleanName = name.trim();
    final cleanSpec = specialization.trim();
    if (cleanName.isEmpty || cleanSpec.isEmpty) {
      throw AppException('Nama dan spesialisasi wajib diisi.');
    }
    await api.post(
      id == null ? 'doctors/create.php' : 'doctors/update.php',
      token: session.token,
      body: {
        if (id != null) 'id': id,
        'name': cleanName,
        'specialization': cleanSpec,
      },
    );
  }

  Future<void> delete(int id) async {
    requireAdmin(session);
    await api.post(
      'doctors/delete.php',
      token: session.token,
      body: {'id': id},
    );
  }
}
