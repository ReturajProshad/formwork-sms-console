import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/tenant.dart';
import '../models/cost_breakdown.dart';
import '../models/send_result.dart';
import '../models/sms_message.dart';
import '../repositories/sms_repository.dart';
import '../repositories/sms_repository_fake.dart';

final currentTenantProvider = Provider<Tenant>((ref) {
  return Tenant.defaultTenant;
});

final smsRepositoryProvider = Provider.family.autoDispose<SmsRepository, String>((ref, tenantId) {
  return FakeSmsRepository(tenantId: tenantId);
});

final costBreakdownProvider = FutureProvider.autoDispose<CostBreakdown>((ref) {
  final tenantId = ref.watch(currentTenantProvider).id;
  final repo = ref.watch(smsRepositoryProvider(tenantId));
  final now = DateTime.now();
  final from = DateTime(now.year, now.month, 1);
  return repo.getCostBreakdown(from: from, to: now);
});

final messagesProvider = FutureProvider.autoDispose<PaginatedMessages>((ref) {
  final tenantId = ref.watch(currentTenantProvider).id;
  final repo = ref.watch(smsRepositoryProvider(tenantId));
  return repo.getMessages(limit: 50);
});

class SendSmsNotifier extends Notifier<AsyncValue<SendResult?>> {
  @override
  AsyncValue<SendResult?> build() => const AsyncValue.data(null);

  void setLoading() => state = const AsyncValue.loading();
  void setData(SendResult result) => state = AsyncValue.data(result);
  void setError(Object error, StackTrace stack) => state = AsyncValue<SendResult?>.error(error, stack);
  void reset() => state = const AsyncValue.data(null);
}

final sendSmsStateProvider = NotifierProvider<SendSmsNotifier, AsyncValue<SendResult?>>(SendSmsNotifier.new);

class ThemeModeNotifier extends Notifier<ThemeMode> {
  @override
  ThemeMode build() => ThemeMode.system;

  void toggle() {
    state = switch (state) {
      ThemeMode.system => ThemeMode.light,
      ThemeMode.light => ThemeMode.dark,
      ThemeMode.dark => ThemeMode.system,
    };
  }
}

final themeModeProvider = NotifierProvider<ThemeModeNotifier, ThemeMode>(ThemeModeNotifier.new);
