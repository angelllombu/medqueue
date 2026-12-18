import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/format.dart';
import '../../core/theme.dart';
import '../../models/appointment.dart';
import '../../providers/auth_provider.dart';
import '../../providers/booking_provider.dart';
import '../../widgets/common.dart';
import 'ticket_screen.dart';

class DashboardScreen extends StatelessWidget {
  final VoidCallback onBooking;
  const DashboardScreen({super.key, required this.onBooking});

  @override
  Widget build(BuildContext context) {
    return AsyncView<List<Appointment>>(
      load: context.read<BookingProvider>().myAppointments,
      builder: (context, all, reload) {
        final today = apiDate(DateTime.now());
        final upcoming = all
            .where((a) => a.status == 'booked' && a.date.compareTo(today) >= 0)
            .toList()
          ..sort((a, b) =>
              '${a.date} ${a.time}'.compareTo('${b.date} ${b.time}'));

        return [
          const PageTitle('Dashboard'),
          Text('Halo, ${context.read<AuthProvider>().user?.name ?? ''}',
              style: const TextStyle(fontSize: 16, color: AppColors.grey)),
          const SizedBox(height: 16),
          const Text('Kunjungan berikutnya',
              style: TextStyle(
                  fontWeight: FontWeight.w700, color: AppColors.navy)),
          if (upcoming.isEmpty)
            const EmptyText('Belum ada booking.')
          else
            Card(
              child: ListTile(
                title: Text(upcoming.first.doctorName),
                subtitle: Text(
                    '${prettyDate(upcoming.first.date)} • ${upcoming.first.time} WIB\nAntrean ${upcoming.first.queueNumber}'),
                isThreeLine: true,
                trailing: const Icon(Icons.chevron_right),
                onTap: () async {
                  await Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => TicketScreen(upcoming.first.id)));
                  reload();
                },
              ),
            ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: onBooking,
            icon: const Icon(Icons.add),
            label: const Text('Booking'),
          ),
        ];
      },
    );
  }
}
