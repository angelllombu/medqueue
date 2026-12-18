import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/format.dart';
import '../../models/appointment.dart';
import '../../models/patient.dart';
import '../../providers/admin_provider.dart';
import '../../widgets/common.dart';
import '../../widgets/form_page.dart';

class PatientsScreen extends StatefulWidget {
  const PatientsScreen({super.key});

  @override
  State<PatientsScreen> createState() => _PatientsScreenState();
}

class _PatientsScreenState extends State<PatientsScreen> {
  String search = '';
  int version = 0;

  Future<void> edit([Patient? p]) async {
    final admin = context.read<AdminProvider>();
    final name = Field('Nama pasien', initial: p?.name ?? '');
    final phone = Field('Nomor HP',
        initial: p?.phone ?? '',
        required: false,
        keyboard: TextInputType.phone);
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => FormPage(
          title: p == null ? 'Pasien walk-in' : 'Ubah pasien',
          fields: [name, phone],
          success: 'Data pasien tersimpan.',
          onSubmit: () => admin.patients.save(p?.id, name.value, phone.value),
        ),
      ),
    );
    if (mounted) setState(() => version++);
  }

  @override
  Widget build(BuildContext context) {
    final admin = context.read<AdminProvider>();
    return Scaffold(
      appBar: AppBar(title: const Text('Data Pasien')),
      floatingActionButton: FloatingActionButton(
          onPressed: () => edit(), child: const Icon(Icons.add)),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              decoration: const InputDecoration(
                  labelText: 'Cari nama atau HP (tekan Enter)',
                  prefixIcon: Icon(Icons.search)),
              onSubmitted: (v) => setState(() => search = v.trim()),
            ),
          ),
          Expanded(
            child: AsyncView<List<Patient>>(
              key: ValueKey('$search-$version'),
              load: () => admin.patients.read(search),
              builder: (context, list, reload) => [
                if (list.isEmpty) const EmptyText('Pasien tidak ditemukan.'),
                for (final p in list)
                  Card(
                    child: ListTile(
                      title: Text(p.name),
                      subtitle: Text(
                          '${p.phone.isEmpty ? '-' : p.phone} • ${p.hasAccount ? 'Punya akun' : 'Walk-in'} • ${p.totalVisits} booking'),
                      onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => PatientHistoryScreen(p))),
                      trailing: IconButton(
                          icon: const Icon(Icons.edit),
                          onPressed: () => edit(p)),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class PatientHistoryScreen extends StatelessWidget {
  final Patient patient;
  const PatientHistoryScreen(this.patient, {super.key});

  @override
  Widget build(BuildContext context) {
    final admin = context.read<AdminProvider>();
    return Scaffold(
      appBar: AppBar(title: Text('Riwayat ${patient.name}')),
      body: AsyncView<List<Appointment>>(
        load: () => admin.appointments.read(patientId: patient.id),
        builder: (context, list, reload) => [
          if (list.isEmpty) const EmptyText('Belum ada kunjungan.'),
          for (final a in list)
            Card(
              child: ListTile(
                title: Text(a.doctorName),
                subtitle: Text('${prettyDate(a.date)} • ${a.time}'),
                trailing: StatusBadge(a.displayStatus),
              ),
            ),
        ],
      ),
    );
  }
}
