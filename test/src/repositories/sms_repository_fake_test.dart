import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:formwork_sms_console/src/core/money.dart';
import 'package:formwork_sms_console/src/models/bulk_send_request.dart';
import 'package:formwork_sms_console/src/repositories/sms_repository.dart';
import 'package:formwork_sms_console/src/repositories/sms_repository_fake.dart';

void main() {
  late FakeSmsRepository repo;

  setUp(() {
    repo = FakeSmsRepository(random: Random(42));
  });

  group('sendSms', () {
    test('returns SendResult with correct fields on success', () async {
      final result = await repo.sendSms(
        to: '+4915112345678',
        body: 'Your code is 123456',
        referenceId: 'opt-1',
      );

      expect(result.messageId, startsWith('SM'));
      expect(result.provider, 'TWILIO');
      expect(result.status, 'ACCEPTED');
      expect(result.segmentCount, 1);
      expect(result.cost, Money.fromDecimalString('0.0079'));
      expect(result.currency, 'EUR');
    });

    test('multi-segment SMS uses exact Money math (no double)', () async {
      final longBody = 'A' * 200;
      final result = await repo.sendSms(
        to: '+4915112345678',
        body: longBody,
        referenceId: 'multi-1',
      );

      expect(result.segmentCount, greaterThanOrEqualTo(2));
      expect(result.cost, Money.fromDecimalString('0.0079') * result.segmentCount);
    });

    test('throws RateLimitException when rate limited', () async {
      repo.simulateRateLimit = true;
      repo.retryAfterSeconds = 30;

      expect(
        () => repo.sendSms(
          to: '+4915112345678',
          body: 'Hello',
          referenceId: 'opt-2',
        ),
        throwsA(isA<RateLimitException>().having(
          (e) => e.retryAfterSeconds,
          'retryAfterSeconds',
          30,
        )),
      );
    });

    test('throws UpstreamFailureException when provider fails', () async {
      repo.simulateUpstreamFailure = true;

      expect(
        () => repo.sendSms(
          to: '+4915112345678',
          body: 'Hello',
          referenceId: 'opt-3',
        ),
        throwsA(isA<UpstreamFailureException>()),
      );
    });

    test('throws NetworkException on network error', () async {
      repo.simulateNetworkError = true;

      expect(
        () => repo.sendSms(
          to: '+4915112345678',
          body: 'Hello',
          referenceId: 'opt-4',
        ),
        throwsA(isA<NetworkException>()),
      );
    });

    test('throws ValidationException for invalid phone number', () async {
      repo.simulateInvalidPhone = true;

      await expectLater(
        repo.sendSms(to: 'invalid', body: 'Hi', referenceId: 'val-1'),
        throwsA(isA<ValidationException>().having(
          (e) => e.errorCode,
          'errorCode',
          'INVALID_PHONE_NUMBER',
        )),
      );
    });

    test('throws UnauthorizedException when token is invalid', () async {
      repo.simulateUnauthorized = true;

      expect(
        () => repo.sendSms(
          to: '+4915112345678',
          body: 'Hello',
          referenceId: 'opt-5',
        ),
        throwsA(isA<UnauthorizedException>()),
      );
    });
  });

  group('bulkSend', () {
    test('returns per-message results with partial failures', () async {
      final request = BulkSendRequest(
        messages: List.generate(
          10,
          (i) => BulkSendRequestMessage(
            to: '+4915112345678',
            body: 'Message $i',
            referenceId: 'bulk-$i',
          ),
        ),
      );

      final result = await repo.bulkSend(request: request);

      expect(result.results.length, 10);
      expect(
        result.results.where((r) => r.status == 'ACCEPTED').length,
        greaterThan(0),
      );
      expect(
        result.results.where((r) => r.status == 'FAILED').length,
        greaterThan(0),
      );
    });

    test('failed items have error details', () async {
      final request = BulkSendRequest(
        messages: [
          BulkSendRequestMessage(
            to: 'invalid-phone',
            body: 'Test',
            referenceId: 'fail-1',
          ),
        ],
      );

      final result = await repo.bulkSend(request: request);

      final failed = result.results.where((r) => r.status == 'FAILED');
      if (failed.isNotEmpty) {
        expect(failed.first.errorCode, 'INVALID_PHONE_NUMBER');
        expect(failed.first.errorMessage, 'must be E.164');
      }
    });

    test('throws NetworkException on network error', () async {
      repo.simulateNetworkError = true;

      final request = BulkSendRequest(messages: [
        BulkSendRequestMessage(to: '+4915112345678', body: 'Hi', referenceId: 'r1'),
      ]);

      await expectLater(
        repo.bulkSend(request: request),
        throwsA(isA<NetworkException>()),
      );
    });

    test('throws UnauthorizedException when unauthorized', () async {
      repo.simulateUnauthorized = true;

      final request = BulkSendRequest(messages: [
        BulkSendRequestMessage(to: '+4915112345678', body: 'Hi', referenceId: 'r2'),
      ]);

      await expectLater(
        repo.bulkSend(request: request),
        throwsA(isA<UnauthorizedException>()),
      );
    });

    test('throws RateLimitException when rate limited', () async {
      repo.simulateRateLimit = true;

      final request = BulkSendRequest(messages: [
        BulkSendRequestMessage(to: '+4915112345678', body: 'Hi', referenceId: 'r3'),
      ]);

      await expectLater(
        repo.bulkSend(request: request),
        throwsA(isA<RateLimitException>()),
      );
    });

    test('throws UpstreamFailureException when provider fails', () async {
      repo.simulateUpstreamFailure = true;

      final request = BulkSendRequest(messages: [
        BulkSendRequestMessage(to: '+4915112345678', body: 'Hi', referenceId: 'r4'),
      ]);

      await expectLater(
        repo.bulkSend(request: request),
        throwsA(isA<UpstreamFailureException>()),
      );
    });
  });

  group('getCostBreakdown', () {
    test('returns typed CostBreakdown with rows', () async {
      final breakdown = await repo.getCostBreakdown(
        from: DateTime(2026, 7, 1),
        to: DateTime(2026, 7, 31),
      );

      expect(breakdown.currency, 'EUR');
      expect(breakdown.totalCost, Money.fromDecimalString('12.4500'));
      expect(breakdown.rows.length, 2);
      expect(breakdown.rows[0].provider, 'TWILIO');
      expect(breakdown.rows[0].totalCost, Money.fromDecimalString('8.2500'));
      expect(breakdown.rows[0].messageCount, 110);
      expect(breakdown.rows[1].provider, 'AWS_SNS');
      expect(breakdown.rows[1].totalCost, Money.fromDecimalString('4.2000'));
      expect(breakdown.rows[1].messageCount, 91);
    });

    test('throws UnauthorizedException when unauthorized', () async {
      repo.simulateUnauthorized = true;

      await expectLater(
        repo.getCostBreakdown(
          from: DateTime(2026, 7, 1),
          to: DateTime(2026, 7, 31),
        ),
        throwsA(isA<UnauthorizedException>()),
      );
    });

    test('throws RateLimitException when rate limited', () async {
      repo.simulateRateLimit = true;
      repo.retryAfterSeconds = 15;

      await expectLater(
        repo.getCostBreakdown(
          from: DateTime(2026, 7, 1),
          to: DateTime(2026, 7, 31),
        ),
        throwsA(isA<RateLimitException>()),
      );
    });
  });

  group('getMessages', () {
    test('returns empty list when no messages sent', () async {
      final page = await repo.getMessages();

      expect(page.items, isEmpty);
      expect(page.nextCursor, isNull);
    });

    test('returns messages after sending SMS', () async {
      await repo.sendSms(
        to: '+4915112345678',
        body: 'Test message',
        referenceId: 'msg-1',
      );

      final page = await repo.getMessages();

      expect(page.items.length, 1);
      expect(page.items[0].messageId, startsWith('SM'));
      expect(page.items[0].recipient, contains('****'));
      expect(page.items[0].status, 'ACCEPTED');
    });

    test('supports cursor pagination', () async {
      for (var i = 0; i < 10; i++) {
        await repo.sendSms(
          to: '+4915112345678',
          body: 'Message $i',
          referenceId: 'page-$i',
        );
      }

      final page1 = await repo.getMessages(limit: 3);
      expect(page1.items.length, 3);
      expect(page1.nextCursor, isNotNull);

      final page2 = await repo.getMessages(
        cursor: page1.nextCursor,
        limit: 3,
      );
      expect(page2.items.length, 3);
    });

    test('throws UnauthorizedException when unauthorized', () async {
      repo.simulateUnauthorized = true;

      await expectLater(
        repo.getMessages(),
        throwsA(isA<UnauthorizedException>()),
      );
    });

    test('throws RateLimitException when rate limited', () async {
      repo.simulateRateLimit = true;

      await expectLater(
        repo.getMessages(),
        throwsA(isA<RateLimitException>()),
      );
    });

    test('throws UpstreamFailureException when provider fails', () async {
      repo.simulateUpstreamFailure = true;

      await expectLater(
        repo.getMessages(),
        throwsA(isA<UpstreamFailureException>()),
      );
    });
  });

  group('tenant isolation', () {
    test('tenant A data does not leak into tenant B', () async {
      final tenantA = FakeSmsRepository(tenantId: 'tenant-a');
      final tenantB = FakeSmsRepository(tenantId: 'tenant-b');

      await tenantA.sendSms(to: '+4915112345678', body: 'A message', referenceId: 'a1');

      final pageA = await tenantA.getMessages();
      final pageB = await tenantB.getMessages();

      expect(pageA.items.length, 1);
      expect(pageB.items, isEmpty);
    });
  });

  group('reset', () {
    test('clears sent messages and resets flags', () async {
      await repo.sendSms(
        to: '+4915112345678',
        body: 'Test',
        referenceId: 'reset-1',
      );
      repo.simulateRateLimit = true;

      repo.reset();

      expect(repo.simulateRateLimit, false);
      final page = await repo.getMessages();
      expect(page.items, isEmpty);
    });
  });
}
