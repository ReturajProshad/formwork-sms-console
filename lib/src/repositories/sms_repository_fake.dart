import 'dart:math';
import '../core/money.dart';
import '../models/bulk_send_request.dart';
import '../models/cost_breakdown.dart';
import '../models/send_result.dart';
import '../models/sms_message.dart';
import 'sms_repository.dart';

class FakeSmsRepository implements SmsRepository {
  final Random _random;
  final List<SmsMessage> _sentMessages = [];
  final String tenantId;
  int _messageCounter = 0;

  FakeSmsRepository({this.tenantId = '', Random? random})
      : _random = random ?? Random();

  Duration delay = Duration.zero;
  double failureRate = 0.0;
  bool simulateInvalidPhone = false;
  bool simulateRateLimit = false;
  int retryAfterSeconds = 5;
  bool simulateUpstreamFailure = false;
  bool simulateNetworkError = false;
  bool simulateUnauthorized = false;

  @override
  Future<SendResult> sendSms({
    required String to,
    required String body,
    required String referenceId,
  }) async {
    await Future.delayed(delay);

    if (simulateNetworkError) {
      throw NetworkException('Connection timed out');
    }
    if (simulateUnauthorized) {
      throw UnauthorizedException();
    }
    if (simulateRateLimit) {
      throw RateLimitException(retryAfterSeconds);
    }
    if (simulateUpstreamFailure) {
      throw UpstreamFailureException();
    }
    if (simulateInvalidPhone) {
      throw ValidationException('INVALID_PHONE_NUMBER', 'must be E.164');
    }
    if (_random.nextDouble() < failureRate) {
      throw NetworkException('Simulated failure');
    }

    _messageCounter++;
    final messageId = 'SM${_messageCounter.toString().padLeft(8, '0')}';
    final segmentCount = body.length > 160 ? (body.length / 153).ceil() : 1;
    final cost = Money.fromDecimalString('0.0079') * segmentCount;

    final result = SendResult(
      messageId: messageId,
      provider: 'TWILIO',
      status: 'ACCEPTED',
      segmentCount: segmentCount,
      cost: cost,
      currency: 'EUR',
    );

    final message = SmsMessage(
      messageId: messageId,
      recipient: '${to.substring(0, 5)}****${to.substring(to.length - 2)}',
      status: 'ACCEPTED',
      segmentCount: segmentCount,
      cost: cost,
      sentAt: DateTime.now(),
    );
    _sentMessages.insert(0, message);

    return result;
  }

  @override
  Future<BulkSendResult> bulkSend({
    required BulkSendRequest request,
  }) async {
    await Future.delayed(delay);

    if (simulateNetworkError) {
      throw NetworkException('Connection timed out');
    }
    if (simulateUnauthorized) {
      throw UnauthorizedException();
    }
    if (simulateRateLimit) {
      throw RateLimitException(retryAfterSeconds);
    }
    if (simulateUpstreamFailure) {
      throw UpstreamFailureException();
    }

    final results = request.messages.map((msg) {
      if (_random.nextDouble() < 0.3) {
        return BulkSendItem(
          status: 'FAILED',
          errorCode: 'INVALID_PHONE_NUMBER',
          errorMessage: 'must be E.164',
        );
      }
      _messageCounter++;
      return BulkSendItem(
        messageId: 'SM${_messageCounter.toString().padLeft(8, '0')}',
        provider: 'TWILIO',
        status: 'ACCEPTED',
        segmentCount: 1,
        cost: Money.fromDecimalString('0.0079'),
        currency: 'EUR',
      );
    }).toList();

    return BulkSendResult(results: results);
  }

  @override
  Future<CostBreakdown> getCostBreakdown({
    required DateTime from,
    required DateTime to,
  }) async {
    await Future.delayed(delay);

    if (simulateNetworkError) {
      throw NetworkException('Connection timed out');
    }
    if (simulateUnauthorized) {
      throw UnauthorizedException();
    }
    if (simulateRateLimit) {
      throw RateLimitException(retryAfterSeconds);
    }
    if (simulateUpstreamFailure) {
      throw UpstreamFailureException();
    }

    return CostBreakdown(
      currency: 'EUR',
      totalCost: Money.fromDecimalString('12.4500'),
      rows: [
        CostBreakdownRow(
          provider: 'TWILIO',
          totalCost: Money.fromDecimalString('8.2500'),
          messageCount: 110,
        ),
        CostBreakdownRow(
          provider: 'AWS_SNS',
          totalCost: Money.fromDecimalString('4.2000'),
          messageCount: 91,
        ),
      ],
    );
  }

  @override
  Future<PaginatedMessages> getMessages({
    String? cursor,
    int limit = 50,
  }) async {
    await Future.delayed(delay);

    if (simulateNetworkError) {
      throw NetworkException('Connection timed out');
    }
    if (simulateUnauthorized) {
      throw UnauthorizedException();
    }
    if (simulateRateLimit) {
      throw RateLimitException(retryAfterSeconds);
    }
    if (simulateUpstreamFailure) {
      throw UpstreamFailureException();
    }

    final startIndex = cursor != null ? int.parse(cursor) : 0;
    final endIndex = startIndex + limit;
    final items = _sentMessages.sublist(
      startIndex,
      endIndex > _sentMessages.length ? _sentMessages.length : endIndex,
    );

    final nextCursor = endIndex < _sentMessages.length
        ? endIndex.toString()
        : null;

    return PaginatedMessages(
      items: items,
      nextCursor: nextCursor,
    );
  }

  void reset() {
    _sentMessages.clear();
    _messageCounter = 0;
    delay = Duration.zero;
    failureRate = 0.0;
    simulateInvalidPhone = false;
    simulateRateLimit = false;
    simulateUpstreamFailure = false;
    simulateNetworkError = false;
    simulateUnauthorized = false;
  }
}
