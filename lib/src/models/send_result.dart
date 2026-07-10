import '../core/money.dart';

class SendResult {
  final String messageId;
  final String provider;
  final String status;
  final int segmentCount;
  final Money cost;
  final String currency;

  const SendResult({
    required this.messageId,
    required this.provider,
    required this.status,
    required this.segmentCount,
    required this.cost,
    required this.currency,
  });

  factory SendResult.fromJson(Map<String, dynamic> json) {
    return SendResult(
      messageId: json['messageId'] as String,
      provider: json['provider'] as String,
      status: json['status'] as String,
      segmentCount: json['segmentCount'] as int,
      cost: Money.fromDecimalString(json['cost'] as String),
      currency: json['currency'] as String,
    );
  }
}

class BulkSendResult {
  final List<BulkSendItem> results;

  const BulkSendResult({required this.results});

  factory BulkSendResult.fromJson(List<dynamic> json) {
    return BulkSendResult(
      results: json
          .map((e) => BulkSendItem.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}

class BulkSendItem {
  final String? messageId;
  final String? provider;
  final String status;
  final int? segmentCount;
  final Money? cost;
  final String? currency;
  final String? errorCode;
  final String? errorMessage;

  const BulkSendItem({
    this.messageId,
    this.provider,
    required this.status,
    this.segmentCount,
    this.cost,
    this.currency,
    this.errorCode,
    this.errorMessage,
  });

  factory BulkSendItem.fromJson(Map<String, dynamic> json) {
    return BulkSendItem(
      messageId: json['messageId'] as String?,
      provider: json['provider'] as String?,
      status: json['status'] as String,
      segmentCount: json['segmentCount'] as int?,
      cost: json['cost'] != null
          ? Money.fromDecimalString(json['cost'] as String)
          : null,
      currency: json['currency'] as String?,
      errorCode: json['errorCode'] as String?,
      errorMessage: json['message'] as String?,
    );
  }
}
