import 'package:flutter/material.dart';

import '../../core/format.dart';
import '../../core/theme.dart';
import '../../models/schedule.dart';
import '../../widgets/common.dart';
import '../../widgets/doctor_card.dart';
import 'confirm_screen.dart';

// Layar 2 di PPT: "Select a Doctor" + tombol "Select Schedule"
class DoctorListScreen extends StatefulWidget {
  final String date;
  final List<Schedule> schedules;

  const DoctorListScreen(
      {super.key, required this.date, required this.schedules});

  @override
  State<DoctorListScreen> createState() => _DoctorListScreenState();
}

class _DoctorListScreenState extends State<DoctorListScreen> {
  String filter = 'Semua';
  int? selectedId;

  @override
  Widget build(BuildContext context) {
    final specs = [
      'Semua',
      ...{for (final s in widget.schedules) s.specialization}
    ];
    final list = filter == 'Semua'
        ? widget.schedules
        : widget.schedules.where((s) => s.specialization == filter).toList();

    Schedule? chosen;
    for (final s in list) {
      if (s.id == selectedId) chosen = s;
    }

    return Scaffold(
      appBar: AppBar(title: const Text('MedQueue')),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
              children: [
                const PageTitle('Select a Doctor'),
                Text(prettyDate(widget.date),
                    style: const TextStyle(color: AppColors.grey)),
                const SizedBox(height: 8),
                if (specs.length > 2)
                  Wrap(
                    spacing: 8,
                    children: [
                      for (final s in specs)
                        ChoiceChip(
                          label: Text(s),
                          selected: filter == s,
                          onSelected: (_) => setState(() => filter = s),
                        ),
                    ],
                  ),
                const SizedBox(height: 8),
                for (final s in list)
                  DoctorCard(
                    schedule: s,
                    selected: s.id == selectedId,
                    onTap: () => setState(() => selectedId = s.id),
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            child: SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: chosen == null
                    ? null
                    : () => Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => ConfirmScreen(chosen!))),
                child: const Text('Select Schedule'),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
