import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../repositories/sms_repository.dart';
import '../repositories/sms_repository_fake.dart';

final smsRepositoryProvider = Provider<SmsRepository>((ref) {
  return FakeSmsRepository();
});
