@Tags(['golden'])
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:formwork_sms_console/main.dart';
import 'package:formwork_sms_console/src/providers/sms_providers.dart';
import 'package:formwork_sms_console/src/repositories/sms_repository_fake.dart';

void main() {
  testWidgets('SmsConsoleScreen golden test', (tester) async {
    final fakeRepo = FakeSmsRepository(tenantId: 'test-tenant');
    fakeRepo.delay = Duration.zero;

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          smsRepositoryProvider.overrideWith((ref, id) => fakeRepo),
        ],
        child: const SmsConsoleApp(),
      ),
    );

    await tester.pumpAndSettle();

    await expectLater(
      find.byType(SmsConsoleApp),
      matchesGoldenFile('goldens/sms_console.png'),
    );
  });
}
