import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/queue.dart';
import '../data/session.dart';
import '../services/queue_service.dart';

class QueueProvider extends ChangeNotifier {
  final QueueService service;
  QueueProvider(Session session) : service = QueueService(session);

  QueueTicket? ticket;
  String? error;
  Timer? _timer;
  int? _appointmentId;

  // Refresh otomatis tiap 5 detik
  void start(int appointmentId) {
    stop();
    _appointmentId = appointmentId;
    ticket = null;
    error = null;
    refresh();
    _timer = Timer.periodic(const Duration(seconds: 5), (_) => refresh());
  }

  Future<void> refresh() async {
    final id = _appointmentId;
    if (id == null) return;
    try {
      final result = await service.read(id);
      if (id != _appointmentId) return; // layar sudah ditutup
      ticket = result;
      error = null;
    } catch (e) {
      if (id != _appointmentId) return;
      error = e.toString();
    }
    notifyListeners();
  }

  // Wajib dipanggil saat layar tiket ditutup
  void stop() {
    _timer?.cancel();
    _timer = null;
    _appointmentId = null;
  }
}
