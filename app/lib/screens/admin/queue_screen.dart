import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/format.dart';
import '../../models/appointment.dart';
import '../../providers/admin_provider.dart';
import '../../widgets/common.dart';

class QueueScreen extends StatefulWidget {
  const QueueScreen({super.key});

  @override
  State<QueueScreen> createState() => _QueueScreenState();
}

class _QueueScreenState extends State<QueueScreen> {
  String? date = apiDate(DateTime.now());

  @override
  Widget build(BuildContext context) {
    final admin = context.read<AdminProvider>();

    return AsyncView<List<Appointment>>(
      key: ValueKey(date),
      load: () => admin.appointments.read(date: date),
      builder: (context, all, reload) {
        final list = all.where((a) => a.status != 'cancelled').toList();

        Future<void> change(Appointment a, String status) async {
          await runAction(
            context,
            () => admin.queues.updateStatus(a.id, status),
            'Antrean ${a.queueNumber} diperbarui.',
          );
          reload();
        }

        return [
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  icon: const Icon(Icons.calendar_month),
                  label: Text(
                    date == null ? 'Semua tanggal' : prettyDate(date!),
                  ),
                  onPressed: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: date == null
                          ? DateTime.now()
                          : DateTime.parse(date!),
                      firstDate: DateTime(2025),
                      lastDate: DateTime(2030),
                    );

                    if (picked != null && mounted) {
                      setState(() {
                        date = apiDate(picked);
                      });
                    }
                  },
                ),
              ),
              IconButton(
                tooltip: 'Tampilkan semua tanggal',
                icon: const Icon(Icons.clear),
                onPressed: date == null
                    ? null
                    : () => setState(() => date = null),
              ),
            ],
          ),
          const SizedBox(height: 12),

          if (list.isEmpty)
            const EmptyText('Belum ada antrean pada tanggal ini.'),

          for (final a in list)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: Column(
                  children: [
                    ListTile(
                      title: Text('${a.queueNumber} | ${a.patientName}'),
                      subtitle: Text(
                        '${a.doctorName}\n${prettyDate(a.date)} | ${a.time}',
                      ),
                      isThreeLine: true,
                      trailing: StatusBadge(a.displayStatus),
                    ),
                    if (a.status == 'booked')
                      Wrap(
                        spacing: 8,
                        children: [
                          FilledButton(
                            onPressed: () => change(a, 'called'),
                            child: const Text('Panggil'),
                          ),
                          OutlinedButton(
                            onPressed: () => change(a, 'done'),
                            child: const Text('Selesai'),
                          ),
                          TextButton(
                            onPressed: () => change(a, 'skipped'),
                            child: const Text('Lewati'),
                          ),
                        ],
                      ),
                  ],
                ),
              ),
            ),
        ];
      },
    );
  }
}
