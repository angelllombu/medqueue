import 'package:flutter/material.dart';

import 'common.dart';

class Field {
  final String label;
  final TextEditingController controller;
  final bool required;
  final bool secret;
  final TextInputType? keyboard;

  Field(this.label,
      {String initial = '',
      this.required = true,
      this.secret = false,
      this.keyboard})
      : controller = TextEditingController(text: initial);

  String get value => secret ? controller.text : controller.text.trim();
}

// Halaman form sederhana: dipakai register, dokter, pasien, password
class FormPage extends StatefulWidget {
  final String title;
  final List<Field> fields;
  final String success;
  final Future<void> Function() onSubmit;

  const FormPage({
    super.key,
    required this.title,
    required this.fields,
    required this.success,
    required this.onSubmit,
  });

  @override
  State<FormPage> createState() => _FormPageState();
}

class _FormPageState extends State<FormPage> {
  final form = GlobalKey<FormState>();
  bool loading = false;

  Future<void> submit() async {
    if (!form.currentState!.validate()) return;
    setState(() => loading = true);
    final ok = await runAction(context, widget.onSubmit, widget.success);
    if (!mounted) return;
    if (ok) {
      Navigator.pop(context, true);
    } else {
      setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.title)),
      body: Form(
        key: form,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            for (final f in widget.fields) ...[
              TextFormField(
                controller: f.controller,
                obscureText: f.secret,
                keyboardType: f.keyboard,
                decoration: InputDecoration(labelText: f.label),
                validator: (v) {
                  if (f.required && v!.trim().isEmpty) {
                    return '${f.label} wajib diisi';
                  }
                  if (f.secret && v!.length < 6) return 'Minimal 6 karakter';
                  return null;
                },
              ),
              const SizedBox(height: 12),
            ],
            FilledButton(
              onPressed: loading ? null : submit,
              child: Text(loading ? 'Menyimpan...' : 'Simpan'),
            ),
          ],
        ),
      ),
    );
  }
}
