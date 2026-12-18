import 'package:flutter/material.dart';

import '../profile_screen.dart';
import 'booking_screen.dart';
import 'dashboard_screen.dart';
import 'history_screen.dart';

class PatientHome extends StatefulWidget {
  const PatientHome({super.key});

  @override
  State<PatientHome> createState() => _PatientHomeState();
}

class _PatientHomeState extends State<PatientHome> {
  int index = 0;
  @override
  Widget build(BuildContext context) {
    final pages = [
      DashboardScreen(onBooking: () => setState(() => index = 1)),
      const BookingScreen(),
      const HistoryScreen(),
      const ProfileScreen(),
    ];
    return Scaffold(
      appBar: AppBar(title: const Text('MedQueue')),
      // Hanya tab aktif yang dibuat, jadi datanya selalu baru
      body: KeyedSubtree(key: ValueKey(index), child: pages[index]),
      bottomNavigationBar: NavigationBar(
        selectedIndex: index,
        onDestinationSelected: (i) => setState(() => index = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home), label: 'Beranda'),
          NavigationDestination(
              icon: Icon(Icons.calendar_month), label: 'Booking'),
          NavigationDestination(icon: Icon(Icons.history), label: 'Riwayat'),
          NavigationDestination(icon: Icon(Icons.person), label: 'Profil'),
        ],
      ),
    );
  }
}
