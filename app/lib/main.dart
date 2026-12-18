import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';

import 'core/theme.dart';
import 'providers/admin_provider.dart';
import 'providers/auth_provider.dart';
import 'providers/booking_provider.dart';
import 'providers/queue_provider.dart';
import 'screens/admin/admin_home.dart';
import 'screens/auth/login_screen.dart';
import 'screens/patient/patient_home.dart';
import 'data/session.dart';

final navigatorKey = GlobalKey<NavigatorState>();

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('id_ID');

  final session = Session();
  final auth = AuthProvider(session);
  await auth.restoreSession();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: auth),
        ChangeNotifierProvider(create: (_) => BookingProvider(session)),
        ChangeNotifierProvider(create: (_) => QueueProvider(session)),
        Provider(create: (_) => AdminProvider(session)),
      ],
      child: const MedQueueApp(),
    ),
  );
}

class MedQueueApp extends StatelessWidget {
  const MedQueueApp({super.key});

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user;

    // Saat logout, tutup semua halaman yang masih menumpuk
    if (user == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        navigatorKey.currentState?.popUntil((route) => route.isFirst);
      });
    }

    return MaterialApp(
      title: 'MedQueue',
      debugShowCheckedModeBanner: false,
      navigatorKey: navigatorKey,
      theme: appTheme,
      home: user == null
          ? const LoginScreen()
          : user.isAdmin
              ? const AdminHome()
              : const PatientHome(),
    );
  }
}
