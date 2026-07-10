import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class SmsConsoleScreen extends ConsumerWidget {
  const SmsConsoleScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: const Text('SMS Console')),
      body: const Center(child: Text('SMS Console')),
    );
  }
}
