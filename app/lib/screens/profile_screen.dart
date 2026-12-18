import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import '../widgets/form_page.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final user = auth.user;
    if (user == null) return const SizedBox();

    void open(Widget page) =>
        Navigator.push(context, MaterialPageRoute(builder: (_) => page));

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const CircleAvatar(radius: 40, child: Icon(Icons.person, size: 40)),
        const SizedBox(height: 12),
        Center(child: Text(user.name, style: const TextStyle(fontSize: 20))),
        Center(child: Text('@${user.username}')),
        if (user.phone.isNotEmpty) Center(child: Text(user.phone)),
        const SizedBox(height: 24),
        ListTile(
          leading: const Icon(Icons.edit),
          title: const Text('Edit profil'),
          onTap: () {
            final name = Field('Nama', initial: user.name);
            final phone = Field('Nomor HP',
                initial: user.phone,
                required: false,
                keyboard: TextInputType.phone);
            open(FormPage(
              title: 'Edit profil',
              fields: [name, if (!user.isAdmin) phone],
              success: 'Profil tersimpan.',
              onSubmit: () => auth.updateProfile(name.value, phone.value),
            ));
          },
        ),
        ListTile(
          leading: const Icon(Icons.lock),
          title: const Text('Ubah password'),
          onTap: () {
            final old = Field('Password lama', secret: true);
            final next = Field('Password baru', secret: true);
            open(FormPage(
              title: 'Ubah password',
              fields: [old, next],
              success: 'Password diubah.',
              onSubmit: () => auth.changePassword(old.value, next.value),
            ));
          },
        ),
        ListTile(
          leading: const Icon(Icons.logout),
          title: const Text('Keluar'),
          onTap: auth.logout,
        ),
      ],
    );
  }
}
