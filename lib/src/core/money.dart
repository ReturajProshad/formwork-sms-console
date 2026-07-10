class Money implements Comparable<Money> {
  final int _scaledAmount;
  static const int _scale = 4;
  static const int _scaleFactor = 10000;

  const Money._(this._scaledAmount);

  factory Money.fromDecimalString(String value) {
    final parts = value.split('.');
    if (parts.length != 2) {
      throw FormatException('Invalid decimal format: $value');
    }
    final intPart = parts[0];
    final fracPart = parts[1].padRight(_scale, '0');
    if (fracPart.length > _scale) {
      throw FormatException('Too many decimal places: $value');
    }
    final scaled = int.parse(intPart) * _scaleFactor + int.parse(fracPart);
    return Money._(scaled);
  }

  static Money zero() => const Money._(0);

  Money operator +(Money other) => Money._(_scaledAmount + other._scaledAmount);

  Money operator -(Money other) => Money._(_scaledAmount - other._scaledAmount);

  Money operator *(int factor) => Money._(_scaledAmount * factor);

  bool operator >(Money other) => _scaledAmount > other._scaledAmount;
  bool operator <(Money other) => _scaledAmount < other._scaledAmount;
  bool operator >=(Money other) => _scaledAmount >= other._scaledAmount;
  bool operator <=(Money other) => _scaledAmount <= other._scaledAmount;

  @override
  bool operator ==(Object other) =>
      other is Money && _scaledAmount == other._scaledAmount;

  @override
  int get hashCode => _scaledAmount.hashCode;

  @override
  int compareTo(Money other) => _scaledAmount.compareTo(other._scaledAmount);

  @override
  String toString() {
    final intPart = _scaledAmount ~/ _scaleFactor;
    final fracPart = (_scaledAmount % _scaleFactor)
        .toString()
        .padLeft(_scale, '0');
    return '$intPart.$fracPart';
  }

  String toDisplayString({String currencySymbol = '€'}) {
    final intPart = _scaledAmount ~/ _scaleFactor;
    final fracPart = (_scaledAmount % _scaleFactor)
        .toString()
        .padLeft(_scale, '0');
    final trimmed = fracPart.replaceAll(RegExp(r'0+$'), '');
    final displayFrac = trimmed.isEmpty ? '' : '.$trimmed';
    return '$currencySymbol$intPart$displayFrac';
  }

  Map<String, dynamic> toJson() => {'cost': toString()};
}

extension MoneyJson on Map<String, dynamic> {
  Money parseMoney(String key) =>
      Money.fromDecimalString(this[key] as String);
}
