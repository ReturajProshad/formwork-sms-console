import '../models/bulk_send_request.dart';
import '../models/cost_breakdown.dart';
import '../models/send_result.dart';
import '../models/sms_message.dart';

class RateLimitException implements Exception {
  final int retryAfterSeconds;
  RateLimitException(this.retryAfterSeconds);

  @override
  String toString() => 'Rate limited. Retry after $retryAfterSeconds seconds.';
}

class UpstreamFailureException implements Exception {
  final String message;
  UpstreamFailureException([this.message = 'Upstream provider failed']);

  @override
  String toString() => message;
}

class UnauthorizedException implements Exception {
  @override
  String toString() => 'Unauthorized. Token may be expired.';
}

class ValidationException implements Exception {
  final String errorCode;
  final String message;
  ValidationException(this.errorCode, this.message);

  @override
  String toString() => '$errorCode: $message';
}

class NetworkException implements Exception {
  final String message;
  NetworkException([this.message = 'Network error']);

  @override
  String toString() => message;
}

abstract class SmsRepository {
  Future<SendResult> sendSms({
    required String to,
    required String body,
    required String referenceId,
  });

  Future<BulkSendResult> bulkSend({
    required BulkSendRequest request,
  });

  Future<CostBreakdown> getCostBreakdown({
    required DateTime from,
    required DateTime to,
  });

  Future<PaginatedMessages> getMessages({
    String? cursor,
    int limit = 50,
  });
}
