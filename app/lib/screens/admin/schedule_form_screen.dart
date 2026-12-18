import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/format.dart';
import '../../models/doctor.dart';
import '../../models/schedule.dart';
import '../../providers/admin_provider.dart';
import '../../widgets/common.dart';

class ScheduleFormScreen extends StatefulWidget {
  final List<Doctor> doctors;
  final Schedule? schedule;

  const ScheduleFormScreen({super.key, required this.doctors, this.schedule});

  @override
  State<ScheduleFormScreen> createState() => _ScheduleFormScreenState();
}

class _ScheduleFormScreenState extends State<ScheduleFormScreen> {
  int? doctorId;
  late DateTime date;
  late TimeOfDay time;
  late final TextEditingController quota;

  @override
  void initState() {
    super.initState();
    final s = widget.schedule;
    doctorId = s?.doctorId;
    date = s == null
        ? DateUtils.dateOnly(DateTime.now())
        : DateTime.parse(s.date);
    final parts = (s?.time ?? '09:00').split(':');
    time = TimeOfDay(hour: int.parse(parts[0]), minute: int.parse(parts[1]));
    quota = TextEditingController(text: '${s?.quota ?? 10}');
  }

  @override
  void dispose() {
    quota.dispose();
    super.dispose();
  }

  String get timeText =>
      '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';

  Future<void> save() async {
    if (doctorId == null) {
      showMessage(context, 'Pilih dokter dulu.', error: true);
      return;
    }
    final admin = context.read<AdminProvider>();
    final ok = await runAction(
      context,
      () => admin.schedules.save(widget.schedule?.id, doctorId!, apiDate(date),
          timeText, int.tryParse(quota.text) ?? 0),
      'Jadwal tersimpan.',
    );
    if (ok && mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
          title: Text(
              widget.schedule == null ? 'Tambah jadwal' : 'Ubah jadwal')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          DropdownButtonFormField<int>(
            initialValue: doctorId,
            decoration: const InputDecoration(labelText: 'Dokter'),
            items: [
              for (final d in widget.doctors)
                DropdownMenuItem(value: d.id, child: Text(d.name)),
            ],
            onChanged: (v) => doctorId = v,
          ),
          ListTile(
            leading: const Icon(Icons.event),
            title: Text(prettyDate(apiDate(date))),
            onTap: () async {
              final today = DateUtils.dateOnly(DateTime.now());
              final picked = await showDatePicker(
                context: context,
                initialDate: date.isBefore(today) ? today : date,
                firstDate: today,
                lastDate: today.add(const Duration(days: 365)),
              );
              if (picked != null && mounted) setState(() => date = picked);
            },
          ),
          ListTile(
            leading: const Icon(Icons.schedule),
            title: Text(timeText),
            onTap: () async {
              final picked =
                  await showTimePicker(context: context, initialTime: time);
              if (picked != null && mounted) setState(() => time = picked);
            },
          ),
          TextField(
            controller: quota,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(labelText: 'Kuota'),
          ),
          const SizedBox(height: 16),
          FilledButton(onPressed: save, child: const Text('Simpan')),
        ],
      ),
    );
  }
}
