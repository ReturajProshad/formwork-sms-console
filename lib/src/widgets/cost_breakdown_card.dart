import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/cost_breakdown.dart';
import '../providers/sms_providers.dart';

class CostBreakdownCard extends ConsumerWidget {
  const CostBreakdownCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final breakdownAsync = ref.watch(costBreakdownProvider);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Monthly Cost', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 12),
            Expanded(
              child: breakdownAsync.when(
                loading: () => const Center(
                  child: Padding(
                    padding: EdgeInsets.all(24),
                    child: CircularProgressIndicator(),
                  ),
                ),
                error: (error, stack) => _ErrorState(
                  message: _errorMessage(error),
                  onRetry: () => ref.invalidate(costBreakdownProvider),
                ),
                data: (breakdown) => SingleChildScrollView(
                  child: Column(
                    children: [
                      ...breakdown.rows.map((row) => _CostRow(row: row)),
                      const Divider(height: 24),
                      _TotalRow(total: breakdown.totalCost.toDisplayString()),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _errorMessage(Object error) {
    if (error is Exception && error.toString().contains('timed out')) {
      return 'Network error. Check your connection.';
    }
    return 'Could not load costs.';
  }
}

class _CostRow extends StatelessWidget {
  final CostBreakdownRow row;

  const _CostRow({required this.row});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Semantics(
        label: 'Provider ${row.provider}, ${row.totalCost.toDisplayString()}, ${row.messageCount} messages',
        child: Row(
          children: [
            Expanded(
              flex: 2,
              child: Text(row.provider, style: Theme.of(context).textTheme.bodyLarge),
            ),
            Expanded(
              flex: 1,
              child: Text(
                row.totalCost.toDisplayString(),
                textAlign: TextAlign.right,
                style: Theme.of(context).textTheme.bodyLarge,
              ),
            ),
            const SizedBox(width: 16),
            Text(
              '${row.messageCount} msgs',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ],
        ),
      ),
    );
  }
}

class _TotalRow extends StatelessWidget {
  final String total;

  const _TotalRow({required this.total});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Total cost $total',
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text('Total', style: Theme.of(context).textTheme.titleMedium),
          Text(total, style: Theme.of(context).textTheme.titleMedium),
        ],
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _ErrorState({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Icon(Icons.cloud_off, color: Theme.of(context).colorScheme.error, size: 32),
            const SizedBox(height: 8),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 12),
            Semantics(
              button: true,
              label: 'Retry loading costs',
              child: OutlinedButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh),
                label: const Text('Retry'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
