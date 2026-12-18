import 'package:flutter/material.dart';

import '../core/format.dart';
import '../core/theme.dart';
import '../models/queue.dart';

// Tiket seperti di PPT: nomor besar dalam kartu pale, label spesialisasi teal
class QueueTicketCard extends StatelessWidget {
  final QueueTicket ticket;
  const QueueTicketCard(this.ticket, {super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const Text('Your Queue Number',
            style: TextStyle(color: AppColors.grey)),
        const SizedBox(height: 12),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 36),
          decoration: BoxDecoration(
            color: AppColors.pale,
            borderRadius: BorderRadius.circular(28),
            boxShadow: const [
              BoxShadow(
                  color: AppColors.shadow,
                  blurRadius: 12,
                  offset: Offset(0, 6))
            ],
          ),
          child: Center(
            child: Text(ticket.queueNumber,
                style: const TextStyle(
                    fontSize: 76,
                    fontWeight: FontWeight.w800,
                    color: AppColors.navy)),
          ),
        ),
        const SizedBox(height: 24),
        Text(ticket.specialization.toUpperCase(),
            style: const TextStyle(
                color: AppColors.teal,
                fontWeight: FontWeight.w700,
                letterSpacing: 1)),
        const SizedBox(height: 6),
        Text('${ticket.doctorName}  •  ${ticket.time} WIB',
            style: const TextStyle(color: AppColors.grey)),
        Text(prettyDate(ticket.date),
            style: const TextStyle(color: AppColors.grey)),
        const SizedBox(height: 20),
        Text('Sedang dilayani: ${ticket.nowServing ?? '-'}',
            style: const TextStyle(
                fontWeight: FontWeight.w600, color: AppColors.navy)),
        if (ticket.displayStatus == 'waiting') ...[
          Text('Antrean di depan: ${ticket.peopleAhead}',
              style: const TextStyle(color: AppColors.grey)),
          Text('Perkiraan tunggu: ${ticket.peopleAhead * 10} menit',
              style: const TextStyle(color: AppColors.grey)),
        ],
      ],
    );
  }
}
