import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/format.dart';
import '../../models/appointment.dart';
import '../../models/doctor.dart';
import '../../providers/admin_provider.dart';
import '../../widgets/common.dart';

class BookingsScreen extends StatefulWidget {
  const BookingsScreen({super.key});

  @override
  State<BookingsScreen> createState() => _BookingsScreenState();
}

class _BookingsScreenState extends State<BookingsScreen> {
  String? date;
  int doctorId = 0; // 0 = semua

  Future<(List<Doctor>, List<Appointment>)> load() async {
    final admin = context.read<AdminProvider>();
    final doctors = await admin.doctors.read();
    final list = await admin.appointments
        .read(date: date, doctorId: doctorId == 0 ? null : doctorId);
    return (doctors, list);
  }

  @override
  Widget build(BuildContext context) {
    return AsyncView<(List<Doctor>, List<Appointment>)>(
      key: ValueKey('$date-$doctorId'), // filter berubah -> muat ulang
      load: load,
      builder: (context, data, reload) {
        final (doctors, list) = data;
        return [
          Row(
            children: [
              OutlinedButton.icon(
                icon: const Icon(Icons.event),
                label: Text(date ?? 'Semua tanggal'),
                onPressed: () async {
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: DateTime.now(),
                    firstDate: DateTime(2025),
                    lastDate: DateTime(2030),
                  );
                  if (picked != null && mounted) {
                    setState(() => date = apiDate(picked));
                  }
                },
              ),
              if (date != null)
                IconButton(
                    icon: const Icon(Icons.clear),
                    onPressed: () => setState(() => date = null)),
            ],
          ),
          DropdownButtonFormField<int>(
            initialValue: doctorId,
            decoration: const InputDecoration(labelText: 'Dokter'),
            items: [
              const DropdownMenuItem(value: 0, child: Text('Semua dokter')),
              for (final d in doctors)
                DropdownMenuItem(value: d.id, child: Text(d.name)),
            ],
            onChanged: (v) => setState(() => doctorId = v ?? 0),
          ),
          const SizedBox(height: 12),
          if (list.isEmpty) const EmptyText('Tidak ada booking.'),
          for (final a in list)
            Card(
              child: ListTile(
                title: Text('${a.queueNumber} • ${a.patientName}'),
                subtitle: Text(
                    '${a.doctorName}\n${prettyDate(a.date)} • ${a.time}'),
                isThreeLine: true,
                trailing: StatusBadge(a.displayStatus),
                onTap: a.status != 'booked' || a.queueStatus == 'called'
                    ? null
                    : () async {
                        if (!await confirmDialog(context,
                            'Batalkan booking ${a.patientName}?')) {
                          return;
                        }
                        if (!context.mounted) return;
                        final admin = context.read<AdminProvider>();
                        await runAction(
                            context,
                            () => admin.appointments.cancel(a.id),
                            'Booking dibatalkan.');
                        reload();
                      },
              ),
            ),
        ];
      },
    );
  }
}
