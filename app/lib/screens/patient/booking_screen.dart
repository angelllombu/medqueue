import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/format.dart';
import '../../core/theme.dart';
import '../../models/schedule.dart';
import '../../providers/booking_provider.dart';
import '../../widgets/calendar_widget.dart';
import '../../widgets/common.dart';
import 'doctor_list_screen.dart';

// Layar 1 di PPT: "Appointment Calendar" + tombol "View Schedule"
class BookingScreen extends StatefulWidget {
  const BookingScreen({super.key});

  @override
  State<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen> {
  late Future<List<Schedule>> future;
  DateTime? selected;

  @override
  void initState() {
    super.initState();
    future = context.read<BookingProvider>().schedules();
  }

  Future<void> reload() async {
    if (!mounted) return;
    final next = context.read<BookingProvider>().schedules();
    setState(() => future = next);
    try {
      await next;
    } catch (_) {
      // error ditampilkan oleh FutureBuilder
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Schedule>>(
      future: future,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('${snapshot.error}', textAlign: TextAlign.center),
                  const SizedBox(height: 12),
                  FilledButton(
                      onPressed: reload, child: const Text('Coba lagi')),
                ],
              ),
            ),
          );
        }

        final all = snapshot.data!;
        // Awal: langsung pilih tanggal terdekat yang punya jadwal
        selected ??= all.isEmpty
            ? DateUtils.dateOnly(DateTime.now())
            : DateTime.parse(all.first.date);
        final day = apiDate(selected!);
        final onDay = all.where((s) => s.date == day).toList();

        return Column(
          children: [
            Expanded(
              child: RefreshIndicator(
                onRefresh: reload,
                child: ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                  children: [
                    const PageTitle('Appointment Calendar'),
                    BookingCalendar(
                      schedules: all,
                      selected: selected!,
                      onSelected: (d) =>
                          setState(() => selected = DateUtils.dateOnly(d)),
                    ),
                    const SizedBox(height: 8),
                    const CalendarLegend(),
                    const SizedBox(height: 12),
                    _DaySummary(date: day, schedules: onDay),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: onDay.isEmpty
                      ? null
                      : () async {
                          await Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (_) => DoctorListScreen(
                                      date: day, schedules: onDay)));
                          reload();
                        },
                  child: const Text('View Schedule'),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

// Kartu pale di bawah kalender: tanggal dan ringkasan jadwal
class _DaySummary extends StatelessWidget {
  final String date;
  final List<Schedule> schedules;
  const _DaySummary({required this.date, required this.schedules});

  @override
  Widget build(BuildContext context) {
    final first = schedules.isEmpty ? null : schedules.first;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.pale,
        borderRadius: BorderRadius.circular(18),
        boxShadow: const [
          BoxShadow(
              color: AppColors.shadow, blurRadius: 8, offset: Offset(0, 3))
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(prettyDate(date),
              style: const TextStyle(
                  fontWeight: FontWeight.w800, color: AppColors.navy)),
          const SizedBox(height: 4),
          if (first == null)
            const Text('Tidak ada jadwal pada tanggal ini.',
                style: TextStyle(color: AppColors.grey))
          else ...[
            Text('${first.specialization}  •  ${first.time} WIB',
                style: const TextStyle(color: AppColors.grey)),
            if (schedules.length > 1)
              Text('${schedules.length} jadwal dokter tersedia',
                  style: const TextStyle(
                      fontSize: 12, color: AppColors.teal)),
          ],
        ],
      ),
    );
  }
}
