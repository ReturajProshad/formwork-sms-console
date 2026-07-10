import '../core/money.dart';

class CostBreakdownRow {
  final String provider;
  final Money totalCost;
  final int messageCount;

  const CostBreakdownRow({
    required this.provider,
    required this.totalCost,
    required this.messageCount,
  });

  factory CostBreakdownRow.fromJson(Map<String, dynamic> json) {
    return CostBreakdownRow(
      provider: json['provider'] as String,
      totalCost: Money.fromDecimalString(json['totalCost'] as String),
      messageCount: json['messageCount'] as int,
    );
  }
}

class CostBreakdown {
  final String currency;
  final Money totalCost;
  final List<CostBreakdownRow> rows;

  const CostBreakdown({
    required this.currency,
    required this.totalCost,
    required this.rows,
  });

  factory CostBreakdown.fromJson(Map<String, dynamic> json) {
    return CostBreakdown(
      currency: json['currency'] as String,
      totalCost: Money.fromDecimalString(json['totalCost'] as String),
      rows: (json['rows'] as List<dynamic>)
          .map((e) => CostBreakdownRow.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}
