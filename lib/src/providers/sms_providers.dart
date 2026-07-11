import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/tenant.dart';
import '../repositories/sms_repository.dart';
import '../repositories/sms_repository_fake.dart';

final currentTenantProvider = Provider<Tenant>((ref) {
  return Tenant.defaultTenant;
});

final smsRepositoryProvider = Provider.family.autoDispose<SmsRepository, String>((ref, tenantId) {
  return FakeSmsRepository(tenantId: tenantId);
});