import 'package:flutter/material.dart';

import '../../core/format.dart';
import '../../core/theme.dart';
import 'ticket_screen.dart';

class ResultScreen extends StatelessWidget {
  final Map<String, dynamic> result;
  const ResultScreen(this.result, {super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Booking berhasil')),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.check_circle, size: 80, color: AppColors.teal),
            const Text('Nomor antrean Anda'),
            Text('${result['queue_number']}',
                style: const TextStyle(
                    fontSize: 72,
                    fontWeight: FontWeight.bold,
                    color: AppColors.navy)),
            Text('${result['doctor_name']}'),
            Text('${prettyDate(result['date'])} • ${result['time']} WIB'),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: () => Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                      builder: (_) =>
                          TicketScreen(toInt(result['appointment_id'])))),
              child: const Text('Lihat tiket antrean'),
            ),
            TextButton(
              onPressed: () =>
                  Navigator.popUntil(context, (route) => route.isFirst),
              child: const Text('Selesai'),
            ),
          ],
        ),
      ),
    );
  }
}
