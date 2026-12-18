import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/doctor.dart';
import '../../providers/admin_provider.dart';
import '../../widgets/common.dart';
import '../../widgets/form_page.dart';

class DoctorsScreen extends StatefulWidget {
  const DoctorsScreen({super.key});

  @override
  State<DoctorsScreen> createState() => _DoctorsScreenState();
}

class _DoctorsScreenState extends State<DoctorsScreen> {
  int version = 0; // naik = muat ulang daftar

  Future<void> edit([Doctor? d]) async {
    final admin = context.read<AdminProvider>();
    final name = Field('Nama dokter', initial: d?.name ?? '');
    final spec = Field('Spesialisasi', initial: d?.specialization ?? '');
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => FormPage(
          title: d == null ? 'Tambah dokter' : 'Ubah dokter',
          fields: [name, spec],
          success: 'Dokter tersimpan.',
          onSubmit: () => admin.doctors.save(d?.id, name.value, spec.value),
        ),
      ),
    );
    if (mounted) setState(() => version++);
  }

  @override
  Widget build(BuildContext context) {
    final admin = context.read<AdminProvider>();
    return Scaffold(
      appBar: AppBar(title: const Text('Kelola Dokter')),
      floatingActionButton: FloatingActionButton(
          onPressed: () => edit(), child: const Icon(Icons.add)),
      body: AsyncView<List<Doctor>>(
        key: ValueKey(version),
        load: admin.doctors.read,
        builder: (context, list, reload) => [
          for (final d in list)
            Card(
              child: ListTile(
                title: Text(d.name),
                subtitle: Text(d.specialization),
                onTap: () => edit(d),
                trailing: IconButton(
                  icon: const Icon(Icons.delete),
                  onPressed: () async {
                    if (!await confirmDialog(context, 'Hapus ${d.name}?')) {
                      return;
                    }
                    if (!context.mounted) return;
                    // Kalau dokter punya jadwal, server menolak dan pesannya tampil
                    await runAction(context, () => admin.doctors.delete(d.id),
                        'Dokter dihapus.');
                    reload();
                  },
                ),
              ),
            ),
        ],
      ),
    );
  }
}
