class BulkSendRequestMessage {
  final String to;
  final String body;
  final String referenceId;

  const BulkSendRequestMessage({
    required this.to,
    required this.body,
    required this.referenceId,
  });

  Map<String, dynamic> toJson() => {
        'to': to,
        'body': body,
        'referenceId': referenceId,
      };
}

class BulkSendRequest {
  final List<BulkSendRequestMessage> messages;

  const BulkSendRequest({required this.messages});

  Map<String, dynamic> toJson() => {
        'messages': messages.map((m) => m.toJson()).toList(),
      };
}
