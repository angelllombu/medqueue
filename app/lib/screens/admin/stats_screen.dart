import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/format.dart';
import '../../core/theme.dart';
import '../../providers/admin_provider.dart';
import '../../widgets/common.dart';

class StatsScreen extends StatelessWidget {
  const StatsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AsyncView<Map<String, dynamic>>(
      load: context.read<AdminProvider>().dashboard.stats,
      builder: (context, s, reload) {
        Widget card(String label, String key) => Card(
              child: ListTile(
                title: Text(label),
                trailing: Text('${s[key]}',
                    style: const TextStyle(
                        fontSize: 28, color: AppColors.navy)),
              ),
            );
        return [
          Text(prettyDate(s['date'])),
          card('Booking hari ini', 'booking_today'),
          card('Antrean menunggu', 'waiting'),
          card('Selesai', 'done'),
          card('Dibatalkan', 'cancelled'),
        ];
      },
    );
  }
}
