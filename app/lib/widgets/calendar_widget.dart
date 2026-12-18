import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:table_calendar/table_calendar.dart';

import '../core/format.dart';
import '../core/theme.dart';
import '../models/schedule.dart';

// Tersedia = hijau muda, penuh = kuning, tidak ada jadwal = abu-abu (nonaktif),
// tanggal terpilih = lingkaran teal (seperti di PPT)
class BookingCalendar extends StatelessWidget {
  final List<Schedule> schedules;
  final DateTime selected;
  final ValueChanged<DateTime> onSelected;

  const BookingCalendar({
    super.key,
    required this.schedules,
    required this.selected,
    required this.onSelected,
  });

  List<Schedule> _on(DateTime day) =>
      schedules.where((s) => s.date == apiDate(day)).toList();

  Widget _cell(DateTime day, {bool isSelected = false}) {
    final list = _on(day);
    final active = list.isNotEmpty;
    final full = active && list.every((s) => s.remaining == 0);

    Color? fill;
    Color textColor = const Color(0xFFB4C0CB); // nonaktif
    if (active) {
      fill = full ? AppColors.amber : AppColors.tealSoft;
      textColor = full ? Colors.white : AppColors.navy;
    }
    if (isSelected) {
      fill = AppColors.teal;
      textColor = Colors.white;
    }

    return Container(
      margin: const EdgeInsets.all(4),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: fill,
        shape: BoxShape.circle,
        boxShadow: isSelected
            ? const [
                BoxShadow(
                    color: AppColors.shadow,
                    blurRadius: 6,
                    offset: Offset(0, 3))
              ]
            : null,
      ),
      child: Text('${day.day}',
          style: TextStyle(
              color: textColor,
              fontWeight: active || isSelected ? FontWeight.w700 : null)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    return Card(
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(8, 8, 8, 12),
        child: TableCalendar(
          locale: 'id_ID',
          firstDay: today,
          lastDay: today.add(const Duration(days: 365)),
          focusedDay: selected,
          rowHeight: 44,
          daysOfWeekHeight: 28,
          availableCalendarFormats: const {CalendarFormat.month: 'Bulan'},
          headerStyle: const HeaderStyle(
            formatButtonVisible: false,
            titleCentered: true,
            titleTextStyle: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: AppColors.navy),
            leftChevronIcon:
                Icon(Icons.chevron_left, color: AppColors.navy),
            rightChevronIcon:
                Icon(Icons.chevron_right, color: AppColors.navy),
          ),
          calendarStyle: const CalendarStyle(outsideDaysVisible: false),
          selectedDayPredicate: (day) => isSameDay(day, selected),
          enabledDayPredicate: (day) => _on(day).isNotEmpty,
          onDaySelected: (day, _) => onSelected(day),
          onPageChanged: (day) =>
              onSelected(day.isBefore(today) ? today : day),
          calendarBuilders: CalendarBuilders(
            // Huruf singkat hari: M S S R K J S (seperti di PPT)
            dowBuilder: (context, day) => Center(
              child: Text(
                DateFormat.E('id_ID').format(day).substring(0, 1),
                style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: AppColors.grey),
              ),
            ),
            defaultBuilder: (context, day, focused) => _cell(day),
            todayBuilder: (context, day, focused) => _cell(day),
            disabledBuilder: (context, day, focused) => _cell(day),
            selectedBuilder: (context, day, focused) =>
                _cell(day, isSelected: true),
          ),
        ),
      ),
    );
  }
}

class CalendarLegend extends StatelessWidget {
  const CalendarLegend({super.key});

  Widget _item(Color color, String label) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
              width: 12,
              height: 12,
              decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
          const SizedBox(width: 6),
          Text(label,
              style: const TextStyle(fontSize: 12, color: AppColors.grey)),
        ],
      );

  @override
  Widget build(BuildContext context) => Wrap(
        spacing: 16,
        runSpacing: 4,
        children: [
          _item(AppColors.tealSoft, 'Tersedia'),
          _item(AppColors.amber, 'Penuh'),
          _item(const Color(0xFFD7E0E7), 'Tidak ada jadwal'),
        ],
      );
}
