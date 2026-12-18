import '../data/session.dart';
import '../models/patient.dart';
import 'api_service.dart';
import 'app_exception.dart';

final _phoneRule = RegExp(r'^\+?[0-9]{8,15}$');

class PatientService {
  final Session session;
  final ApiService api = ApiService();
  PatientService(this.session);

  Future<List<Patient>> read(String search) async {
    requireAdmin(session);
    final suffix = '?search=${Uri.encodeQueryComponent(search)}';
    final data = await api.get('patients/read.php$suffix', token: session.token);
    return (data as List)
        .map((e) => Patient.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  Future<void> save(int? id, String name, String phone) async {
    requireAdmin(session);
    final cleanName = name.trim();
    final cleanPhone = phone.trim();
    if (cleanName.isEmpty) throw AppException('Nama wajib diisi.');
    if (cleanPhone.isNotEmpty && !_phoneRule.hasMatch(cleanPhone)) {
      throw AppException('Nomor HP tidak valid (8-15 angka).');
    }
    await api.post(
      id == null ? 'patients/create.php' : 'patients/update.php',
      token: session.token,
      body: {
        if (id != null) 'id': id,
        'name': cleanName,
        'phone': cleanPhone,
      },
    );
  }
}
