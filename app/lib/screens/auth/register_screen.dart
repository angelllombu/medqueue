import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/auth_provider.dart';
import '../../widgets/form_page.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final name = Field('Nama lengkap');
  final username = Field('Username');
  final password = Field('Password', secret: true);
  final phone =
      Field('Nomor HP', required: false, keyboard: TextInputType.phone);

  @override
  Widget build(BuildContext context) {
    return FormPage(
      title: 'Daftar akun pasien',
      fields: [name, username, password, phone],
      success: 'Registrasi berhasil. Silakan login.',
      onSubmit: () => context.read<AuthProvider>().register(
          name.value, username.value, password.value, phone.value),
    );
  }
}
