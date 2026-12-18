import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/format.dart';
import '../../models/schedule.dart';
import '../../providers/booking_provider.dart';
import '../../widgets/common.dart';
import 'result_screen.dart';

class ConfirmScreen extends StatefulWidget {
  final Schedule schedule;
  const ConfirmScreen(this.schedule, {super.key});

  @override
  State<ConfirmScreen> createState() => _ConfirmScreenState();
}

class _ConfirmScreenState extends State<ConfirmScreen> {
  bool loading = false;

  Future<void> confirm() async {
    setState(() => loading = true);
    try {
      final result =
          await context.read<BookingProvider>().book(widget.schedule.id);
      if (!mounted) return;
      Navigator.pushReplacement(context,
          MaterialPageRoute(builder: (_) => ResultScreen(result)));
    } catch (e) {
      if (!mounted) return;
      showMessage(context, e.toString(), error: true);
      setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.schedule;
    return Scaffold(
      appBar: AppBar(title: const Text('Konfirmasi booking')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Column(
              children: [
                ListTile(
                    leading: const Icon(Icons.person),
                    title: Text(s.doctorName),
                    subtitle: Text(s.specialization)),
                ListTile(
                    leading: const Icon(Icons.event),
                    title: Text(prettyDate(s.date))),
                ListTile(
                    leading: const Icon(Icons.schedule),
                    title: Text('${s.time} WIB')),
              ],
            ),
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: loading ? null : confirm,
            child: Text(loading ? 'Memproses...' : 'Konfirmasi'),
          ),
          OutlinedButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
        ],
      ),
    );
  }
}
