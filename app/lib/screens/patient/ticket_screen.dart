import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme.dart';
import '../../providers/booking_provider.dart';
import '../../providers/queue_provider.dart';
import '../../widgets/common.dart';
import '../../widgets/queue_ticket_card.dart';

// Layar 3 di PPT: "Tiket Antrean" + bar "Status: Waiting"
class TicketScreen extends StatefulWidget {
  final int appointmentId;
  const TicketScreen(this.appointmentId, {super.key});

  @override
  State<TicketScreen> createState() => _TicketScreenState();
}

class _TicketScreenState extends State<TicketScreen> {
  late final QueueProvider queue;

  @override
  void initState() {
    super.initState();
    queue = context.read<QueueProvider>();
    // Setelah frame pertama, supaya notifyListeners aman
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) queue.start(widget.appointmentId);
    });
  }

  @override
  void dispose() {
    queue.stop(); // hentikan timer
    super.dispose();
  }

  Future<void> cancel() async {
    if (!await confirmDialog(context, 'Batalkan booking ini?')) return;
    if (!mounted) return;
    final booking = context.read<BookingProvider>();
    final ok = await runAction(context,
        () => booking.cancel(widget.appointmentId), 'Booking dibatalkan.');
    if (ok) queue.refresh();
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<QueueProvider>();
    final t = state.ticket?.appointmentId == widget.appointmentId
        ? state.ticket
        : null;

    return Scaffold(
      appBar: AppBar(title: const Text('MedQueue')),
      body: Column(
        children: [
          Expanded(
            child: RefreshIndicator(
              onRefresh: queue.refresh,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                children: [
                  const PageTitle('Tiket Antrean'),
                  if (state.error != null)
                    Text(state.error!,
                        style: const TextStyle(color: Colors.red)),
                  if (t == null && state.error == null)
                    const Center(child: CircularProgressIndicator()),
                  if (t != null) QueueTicketCard(t),
                  if (t != null &&
                      t.appointmentStatus == 'booked' &&
                      t.status != 'called') ...[
                    const SizedBox(height: 20),
                    OutlinedButton(
                        onPressed: cancel,
                        child: const Text('Batalkan booking')),
                  ],
                ],
              ),
            ),
          ),
          if (t != null)
            Container(
              width: double.infinity,
              margin: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              padding: const EdgeInsets.symmetric(vertical: 14),
              decoration: BoxDecoration(
                color: AppColors.teal,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Text('Status: ${statusLabel(t.displayStatus)}',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: 16)),
            ),
        ],
      ),
    );
  }
}
