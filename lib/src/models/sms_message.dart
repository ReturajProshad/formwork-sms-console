import '../core/money.dart';

class SmsMessage {
  final String messageId;
  final String recipient;
  final String status;
  final int segmentCount;
  final Money cost;
  final DateTime sentAt;

  const SmsMessage({
    required this.messageId,
    required this.recipient,
    required this.status,
    required this.segmentCount,
    required this.cost,
    required this.sentAt,
  });

  factory SmsMessage.fromJson(Map<String, dynamic> json) {
    return SmsMessage(
      messageId: json['messageId'] as String,
      recipient: json['recipient'] as String,
      status: json['status'] as String,
      segmentCount: json['segmentCount'] as int,
      cost: Money.fromDecimalString(json['cost'] as String),
      sentAt: DateTime.parse(json['sentAt'] as String),
    );
  }
}

class PaginatedMessages {
  final List<SmsMessage> items;
  final String? nextCursor;

  const PaginatedMessages({required this.items, this.nextCursor});

  factory PaginatedMessages.fromJson(Map<String, dynamic> json) {
    return PaginatedMessages(
      items: (json['items'] as List<dynamic>)
          .map((e) => SmsMessage.fromJson(e as Map<String, dynamic>))
          .toList(),
      nextCursor: json['nextCursor'] as String?,
    );
  }
}
