import 'package:flutter/material.dart';

import '../core/theme.dart';

void showMessage(BuildContext context, String text, {bool error = false}) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(
      content: Text(text),
      backgroundColor: error ? Colors.red.shade700 : AppColors.teal,
    ));
}

// Jalankan aksi ke server, tampilkan pesan sukses / gagal
Future<bool> runAction(
    BuildContext context, Future<void> Function() action, String success) async {
  try {
    await action();
    if (context.mounted) showMessage(context, success);
    return true;
  } catch (e) {
    if (context.mounted) showMessage(context, e.toString(), error: true);
    return false;
  }
}

Future<bool> confirmDialog(BuildContext context, String question) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      content: Text(question),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Tidak')),
        FilledButton(
            onPressed: () => Navigator.pop(ctx, true), child: const Text('Ya')),
      ],
    ),
  );
  return result ?? false;
}

// Loading, error, tarik-untuk-refresh dalam satu widget
class AsyncView<T> extends StatefulWidget {
  final Future<T> Function() load;
  final List<Widget> Function(
      BuildContext context, T data, VoidCallback reload) builder;

  const AsyncView({super.key, required this.load, required this.builder});

  @override
  State<AsyncView<T>> createState() => _AsyncViewState<T>();
}

class _AsyncViewState<T> extends State<AsyncView<T>> {
  late Future<T> future;

  @override
  void initState() {
    super.initState();
    future = widget.load();
  }

  Future<void> reload() async {
    if (!mounted) return;
    final next = widget.load();
    setState(() {
      future = next;
    });
    try {
      await next;
    } catch (_) {
      // error ditampilkan oleh FutureBuilder
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<T>(
      future: future,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('${snapshot.error}', textAlign: TextAlign.center),
                  const SizedBox(height: 12),
                  FilledButton(
                      onPressed: reload, child: const Text('Coba lagi')),
                ],
              ),
            ),
          );
        }
        return RefreshIndicator(
          onRefresh: reload,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
            children: widget.builder(context, snapshot.data as T, reload),
          ),
        );
      },
    );
  }
}

// Label status memakai istilah di PPT: Waiting, Called, Done
String statusLabel(String status) => switch (status) {
      'waiting' => 'Waiting',
      'called' => 'Called',
      'done' => 'Done',
      'skipped' => 'Skipped',
      'cancelled' => 'Cancelled',
      _ => status,
    };

class StatusBadge extends StatelessWidget {
  final String status;
  const StatusBadge(this.status, {super.key});

  @override
  Widget build(BuildContext context) {
    final color = switch (status) {
      'waiting' => const Color(0xFFB7791F),
      'called' => AppColors.blue,
      'done' => const Color(0xFF2E9A8F),
      'skipped' => AppColors.grey,
      'cancelled' => const Color(0xFFC0392B),
      _ => Colors.grey,
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
          color: color, borderRadius: BorderRadius.circular(12)),
      child: Text(statusLabel(status),
          style: const TextStyle(color: Colors.white, fontSize: 12)),
    );
  }
}

// Judul halaman besar di bawah AppBar, seperti di desain PPT
class PageTitle extends StatelessWidget {
  final String text;
  const PageTitle(this.text, {super.key});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: Text(text,
            style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: AppColors.navy)),
      );
}

class EmptyText extends StatelessWidget {
  final String text;
  const EmptyText(this.text, {super.key});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.all(32),
        child: Center(child: Text(text, textAlign: TextAlign.center)),
      );
}
