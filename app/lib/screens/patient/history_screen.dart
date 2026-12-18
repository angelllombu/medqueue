import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/format.dart';
import '../../models/appointment.dart';
import '../../providers/booking_provider.dart';
import '../../widgets/common.dart';
import 'ticket_screen.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AsyncView<List<Appointment>>(
      load: context.read<BookingProvider>().myAppointments,
      builder: (context, list, reload) => [
        const PageTitle('Riwayat Kunjungan'),
        if (list.isEmpty) const EmptyText('Belum ada riwayat kunjungan.'),
        for (final a in list)
          Card(
            child: ListTile(
              title: Text('${a.queueNumber} • ${a.doctorName}'),
              subtitle: Text('${prettyDate(a.date)} • ${a.time} WIB'),
              trailing: StatusBadge(a.displayStatus),
              onTap: () async {
                await Navigator.push(context,
                    MaterialPageRoute(builder: (_) => TicketScreen(a.id)));
                reload();
              },
            ),
          ),
      ],
    );
  }
}
