import 'package:flutter/material.dart';

import '../profile_screen.dart';
import 'bookings_screen.dart';
import 'doctors_screen.dart';
import 'patients_screen.dart';
import 'queue_screen.dart';
import 'schedules_screen.dart';
import 'stats_screen.dart';

class AdminHome extends StatefulWidget {
  const AdminHome({super.key});

  @override
  State<AdminHome> createState() => _AdminHomeState();
}

class _AdminHomeState extends State<AdminHome> {
  int index = 0;
  static const titles = ['Statistik', 'Antrean', 'Booking', 'Data', 'Profil'];

  @override
  Widget build(BuildContext context) {
    const pages = [
      StatsScreen(),
      QueueScreen(),
      BookingsScreen(),
      _DataMenu(),
      ProfileScreen(),
    ];
    return Scaffold(
      appBar: AppBar(title: Text('Admin • ${titles[index]}')),
      body: KeyedSubtree(key: ValueKey(index), child: pages[index]),
      bottomNavigationBar: NavigationBar(
        selectedIndex: index,
        onDestinationSelected: (i) => setState(() => index = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.bar_chart), label: 'Statistik'),
          NavigationDestination(icon: Icon(Icons.people), label: 'Antrean'),
          NavigationDestination(icon: Icon(Icons.list_alt), label: 'Booking'),
          NavigationDestination(icon: Icon(Icons.folder), label: 'Data'),
          NavigationDestination(icon: Icon(Icons.person), label: 'Profil'),
        ],
      ),
    );
  }
}

class _DataMenu extends StatelessWidget {
  const _DataMenu();

  @override
  Widget build(BuildContext context) {
    Widget item(IconData icon, String title, Widget page) => Card(
          child: ListTile(
            leading: Icon(icon),
            title: Text(title),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.push(
                context, MaterialPageRoute(builder: (_) => page)),
          ),
        );

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        item(Icons.medical_services, 'Kelola Dokter', const DoctorsScreen()),
        item(Icons.calendar_month, 'Kelola Jadwal', const SchedulesScreen()),
        item(Icons.groups, 'Data Pasien', const PatientsScreen()),
      ],
    );
  }
}
