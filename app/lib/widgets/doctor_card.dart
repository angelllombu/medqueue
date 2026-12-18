import 'package:flutter/material.dart';

import '../core/theme.dart';
import '../models/schedule.dart';

// Kartu dokter seperti di PPT: lingkaran "+", nama, spesialisasi, jam (teal)
class DoctorCard extends StatelessWidget {
  final Schedule schedule;
  final bool selected;
  final VoidCallback onTap;

  const DoctorCard({
    super.key,
    required this.schedule,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final full = schedule.remaining == 0;
    final radius = BorderRadius.circular(18);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Material(
        color: full ? const Color(0xFFE6EAEE) : AppColors.pale,
        elevation: full ? 0 : 3,
        shadowColor: AppColors.shadow,
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: BorderSide(
              color: selected ? AppColors.teal : Colors.transparent, width: 2),
        ),
        child: InkWell(
          borderRadius: radius,
          onTap: full ? null : onTap,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 26,
                  backgroundColor: Colors.white,
                  child: Icon(selected ? Icons.check : Icons.add,
                      color: full ? AppColors.grey : AppColors.blue),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(schedule.doctorName,
                          style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              color: AppColors.navy)),
                      Text(schedule.specialization,
                          style: const TextStyle(
                              fontSize: 12, color: AppColors.grey)),
                      const SizedBox(height: 4),
                      Text('${schedule.time} WIB',
                          style: TextStyle(
                              fontWeight: FontWeight.w700,
                              color: full ? AppColors.grey : AppColors.teal)),
                    ],
                  ),
                ),
                Text(full ? 'Penuh' : 'Sisa ${schedule.remaining}',
                    style: const TextStyle(
                        fontSize: 12, color: AppColors.grey)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
