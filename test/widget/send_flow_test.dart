import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:formwork_sms_console/main.dart';
import 'package:formwork_sms_console/src/core/money.dart';
import 'package:formwork_sms_console/src/models/cost_breakdown.dart';
import 'package:formwork_sms_console/src/models/sms_message.dart';
import 'package:formwork_sms_console/src/providers/sms_providers.dart';
import 'package:formwork_sms_console/src/repositories/sms_repository_fake.dart';

final _mockCost = CostBreakdown(
  currency: 'EUR',
  rows: [
    CostBreakdownRow(
      provider: 'Mock',
      totalCost: Money.fromDecimalString('0.0158'),
      messageCount: 2,
    ),
  ],
  totalCost: Money.fromDecimalString('0.0158'),
);

final _mockMessages = PaginatedMessages(items: [], nextCursor: null);

Widget createApp({FakeSmsRepository? repo}) {
  final fakeRepo = repo ?? FakeSmsRepository(tenantId: 'test-tenant');
  return ProviderScope(
    overrides: [
      smsRepositoryProvider.overrideWith((ref, id) => fakeRepo),
      costBreakdownProvider.overrideWith((ref) => _mockCost),
      messagesProvider.overrideWith((ref) => _mockMessages),
    ],
    child: const SmsConsoleApp(),
  );
}

void main() {
  testWidgets('form rejects phone without + prefix', (tester) async {
    await tester.pumpWidget(createApp());
    await tester.pumpAndSettle();

    final phoneField = find.widgetWithText(TextField, 'Phone number');
    await tester.enterText(phoneField, 'invalid-phone');
    await tester.pumpAndSettle();

    final bodyField = find.widgetWithText(TextField, 'Message');
    await tester.enterText(bodyField, 'Hello');
    await tester.pumpAndSettle();

    await tester.tap(find.text('Send'));
    await tester.pumpAndSettle();

    expect(find.text('Must be in E.164 format (e.g. +49...)'), findsOneWidget);
  });

  testWidgets('send shows success snackbar', (tester) async {
    final fakeRepo = FakeSmsRepository(tenantId: 'test-tenant');
    fakeRepo.delay = Duration.zero;

    await tester.pumpWidget(createApp(repo: fakeRepo));
    await tester.pumpAndSettle();

    final phoneField = find.widgetWithText(TextField, 'Phone number');
    await tester.enterText(phoneField, '+4915112345678');
    await tester.pumpAndSettle();

    final bodyField = find.widgetWithText(TextField, 'Message');
    await tester.enterText(bodyField, 'Hello');
    await tester.pumpAndSettle();

    await tester.tap(find.text('Send'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Sent via'), findsOneWidget);
  });

  testWidgets('send shows rate limit snackbar on 429', (tester) async {
    final fakeRepo = FakeSmsRepository(tenantId: 'test-tenant');
    fakeRepo.delay = Duration.zero;
    fakeRepo.simulateRateLimit = true;
    fakeRepo.retryAfterSeconds = 120;

    await tester.pumpWidget(createApp(repo: fakeRepo));
    await tester.pumpAndSettle();

    final phoneField = find.widgetWithText(TextField, 'Phone number');
    await tester.enterText(phoneField, '+4915112345678');
    await tester.pumpAndSettle();

    final bodyField = find.widgetWithText(TextField, 'Message');
    await tester.enterText(bodyField, 'Hello');
    await tester.pumpAndSettle();

    await tester.tap(find.text('Send'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Rate limited. Try again in 120s.'), findsOneWidget);
  });

  testWidgets('send shows network error snackbar', (tester) async {
    final fakeRepo = FakeSmsRepository(tenantId: 'test-tenant');
    fakeRepo.delay = Duration.zero;
    fakeRepo.simulateNetworkError = true;

    await tester.pumpWidget(createApp(repo: fakeRepo));
    await tester.pumpAndSettle();

    final phoneField = find.widgetWithText(TextField, 'Phone number');
    await tester.enterText(phoneField, '+4915112345678');
    await tester.pumpAndSettle();

    final bodyField = find.widgetWithText(TextField, 'Message');
    await tester.enterText(bodyField, 'Hello');
    await tester.pumpAndSettle();

    await tester.tap(find.text('Send'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Connection timed out'), findsOneWidget);
  });

  testWidgets('send button shows loading state while sending', (tester) async {
    final fakeRepo = FakeSmsRepository(tenantId: 'test-tenant');
    fakeRepo.delay = const Duration(milliseconds: 200);

    await tester.pumpWidget(createApp(repo: fakeRepo));
    await tester.pumpAndSettle();

    final phoneField = find.widgetWithText(TextField, 'Phone number');
    await tester.enterText(phoneField, '+4915112345678');
    await tester.pump();

    final bodyField = find.widgetWithText(TextField, 'Message');
    await tester.enterText(bodyField, 'Hello');
    await tester.pump();

    await tester.tap(find.text('Send'));
    await tester.pump();

    expect(find.text('Sending...'), findsOneWidget);
    expect(find.text('Send'), findsNothing);

    // Let the pending timer complete so the test framework is happy
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
  });
}
