import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/sms_providers.dart';
import '../widgets/send_form.dart';
import '../widgets/cost_breakdown_card.dart';
import '../widgets/message_list.dart';

class SmsConsoleScreen extends ConsumerWidget {
  const SmsConsoleScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('SMS Console'),
        actions: [
          Semantics(
            button: true,
            label: 'Toggle theme',
            child: IconButton(
              icon: Icon(
                Theme.of(context).brightness == Brightness.dark
                    ? Icons.light_mode
                    : Icons.dark_mode,
              ),
              onPressed: () => ref.read(themeModeProvider.notifier).toggle(),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            if (constraints.maxWidth >= 600) {
              return _DesktopLayout();
            }
            return _MobileLayout();
          },
        ),
      ),
    );
  }
}

class _DesktopLayout extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 2,
            child: Column(
              children: [
                const SendForm(),
                const SizedBox(height: 16),
                const Expanded(child: CostBreakdownCard()),
              ],
            ),
          ),
          const SizedBox(width: 16),
          const Expanded(
            flex: 3,
            child: MessageList(),
          ),
        ],
      ),
    );
  }
}

class _MobileLayout extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          const SendForm(),
          const SizedBox(height: 16),
          SizedBox(
            height: 200,
            child: const CostBreakdownCard(),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 400,
            child: const MessageList(),
          ),
        ],
      ),
    );
  }
}
