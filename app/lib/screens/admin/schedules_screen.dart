import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/format.dart';
import '../../models/doctor.dart';
import '../../models/schedule.dart';
import '../../providers/admin_provider.dart';
import '../../widgets/common.dart';
import 'schedule_form_screen.dart';

class SchedulesScreen extends StatefulWidget {
  const SchedulesScreen({super.key});

  @override
  State<SchedulesScreen> createState() => _SchedulesScreenState();
}

class _SchedulesScreenState extends State<SchedulesScreen> {
  int version = 0;

  Future<void> edit([Schedule? s]) async {
    final admin = context.read<AdminProvider>();
    List<Doctor> doctors;
    try {
      doctors = await admin.doctors.read();
    } catch (e) {
      if (mounted) showMessage(context, e.toString(), error: true);
      return;
    }
    if (!mounted) return;
    await Navigator.push(
        context,
        MaterialPageRoute(
            builder: (_) => ScheduleFormScreen(doctors: doctors, schedule: s)));
    if (mounted) setState(() => version++);
  }

  @override
  Widget build(BuildContext context) {
    final admin = context.read<AdminProvider>();
    return Scaffold(
      appBar: AppBar(title: const Text('Kelola Jadwal')),
      floatingActionButton: FloatingActionButton(
          onPressed: () => edit(), child: const Icon(Icons.add)),
      body: AsyncView<List<Schedule>>(
        key: ValueKey(version),
        load: admin.schedules.upcoming,
        builder: (context, list, reload) => [
          if (list.isEmpty) const EmptyText('Belum ada jadwal mendatang.'),
          for (final s in list)
            Card(
              child: ListTile(
                title: Text(s.doctorName),
                subtitle: Text(
                    '${prettyDate(s.date)} • ${s.time}\nKuota ${s.quota}, sisa ${s.remaining}'),
                isThreeLine: true,
                onTap: () => edit(s),
                trailing: IconButton(
                  icon: const Icon(Icons.delete),
                  onPressed: () async {
                    if (!await confirmDialog(context, 'Hapus jadwal ini?')) {
                      return;
                    }
                    if (!context.mounted) return;
                    await runAction(context,
                        () => admin.schedules.delete(s.id), 'Jadwal dihapus.');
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
