import 'package:intl/intl.dart';

// 2026-12-11 (format server)
String apiDate(DateTime d) => DateFormat('yyyy-MM-dd').format(d);

// Jumat, 11 Des 2026 (untuk ditampilkan)
String prettyDate(String date) =>
    DateFormat('EEEE, d MMM yyyy', 'id_ID').format(DateTime.parse(date));

int toInt(dynamic v) => v == null ? 0 : int.parse(v.toString());
