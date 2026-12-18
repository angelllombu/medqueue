import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/session.dart';
import '../models/user.dart';
import '../services/auth_service.dart';

class AuthProvider extends ChangeNotifier {
  final Session session;
  final AuthService service;

  AuthProvider(this.session) : service = AuthService(session);

  User? get user => session.user;

  Future<void> restoreSession() async {
    final prefs = await SharedPreferences.getInstance();

    final savedToken = prefs.getString('auth_token');
    final savedUser = prefs.getString('auth_user');
    final savedPatientId = prefs.getInt('patient_id');

    if (savedToken == null || savedUser == null) return;

    try {
      session.token = savedToken;
      session.user = User.fromJson(
        jsonDecode(savedUser) as Map<String, dynamic>,
      );
      session.patientId = savedPatientId;
    } catch (_) {
      session.user = null;
      session.token = null;
      session.patientId = null;

      await prefs.remove('auth_token');
      await prefs.remove('auth_user');
      await prefs.remove('patient_id');
    }
  }

  Future<void> _saveSession() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setString('auth_token', session.token!);
    await prefs.setString('auth_user', jsonEncode(session.user!.toJson()));

    if (session.patientId != null) {
      await prefs.setInt('patient_id', session.patientId!);
    } else {
      await prefs.remove('patient_id');
    }
  }

  Future<void> login(String username, String password) async {
    await service.login(username, password);
    await _saveSession();
    notifyListeners();
  }

  Future<void> register(
    String name,
    String username,
    String password,
    String phone,
  ) async {
    await service.register(name, username, password, phone);
  }

  Future<void> updateProfile(String name, String phone) async {
    await service.updateProfile(name, phone);
    await _saveSession();
    notifyListeners();
  }

  Future<void> changePassword(String oldPassword, String newPassword) async {
    await service.changePassword(oldPassword, newPassword);
  }

  Future<void> logout() async {
    session.user = null;
    session.token = null;
    session.patientId = null;

    final prefs = await SharedPreferences.getInstance();

    await prefs.remove('auth_token');
    await prefs.remove('auth_user');
    await prefs.remove('patient_id');

    notifyListeners();
  }
}
