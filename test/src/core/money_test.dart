import 'package:flutter_test/flutter_test.dart';
import 'package:formwork_sms_console/src/core/money.dart';

void main() {
  group('Money.fromDecimalString', () {
    test('parses "0.1500" correctly', () {
      final money = Money.fromDecimalString('0.1500');
      expect(money.toString(), '0.1500');
    });

    test('parses "12.4500" correctly', () {
      final money = Money.fromDecimalString('12.4500');
      expect(money.toString(), '12.4500');
    });

    test('parses "0.0079" correctly', () {
      final money = Money.fromDecimalString('0.0079');
      expect(money.toString(), '0.0079');
    });

    test('parses "0.0000" correctly', () {
      final money = Money.fromDecimalString('0.0000');
      expect(money.toString(), '0.0000');
    });

    test('throws on too many decimal places', () {
      expect(
        () => Money.fromDecimalString('0.12345'),
        throwsFormatException,
      );
    });

    test('throws on invalid format', () {
      expect(
        () => Money.fromDecimalString('not-a-number'),
        throwsFormatException,
      );
    });
  });

  group('Money arithmetic', () {
    test('0.0079 * 3 equals exactly 0.0237 (not 0.023700000000000002)', () {
      final rate = Money.fromDecimalString('0.0079');
      final result = rate * 3;
      expect(result.toString(), '0.0237');
      // This would fail with double: 0.0079 * 3 = 0.023700000000000002
    });

    test('addition works exactly', () {
      final a = Money.fromDecimalString('8.2500');
      final b = Money.fromDecimalString('4.2000');
      final sum = a + b;
      expect(sum.toString(), '12.4500');
    });

    test('subtraction works exactly', () {
      final a = Money.fromDecimalString('12.4500');
      final b = Money.fromDecimalString('4.2000');
      final diff = a - b;
      expect(diff.toString(), '8.2500');
    });

    test('multiplication by int is exact', () {
      final cost = Money.fromDecimalString('0.1500');
      final total = cost * 110;
      expect(total.toString(), '16.5000');
    });

    test('zero is identity for addition', () {
      final a = Money.fromDecimalString('5.0000');
      expect((a + Money.zero()).toString(), '5.0000');
    });
  });

  group('Money comparison', () {
    test('greater than works', () {
      expect(
        Money.fromDecimalString('10.0000') > Money.fromDecimalString('5.0000'),
        isTrue,
      );
    });

    test('less than works', () {
      expect(
        Money.fromDecimalString('3.0000') < Money.fromDecimalString('7.0000'),
        isTrue,
      );
    });

    test('equality works for same values', () {
      expect(
        Money.fromDecimalString('0.1500') == Money.fromDecimalString('0.1500'),
        isTrue,
      );
    });

    test('equality fails for different values', () {
      expect(
        Money.fromDecimalString('0.1500') == Money.fromDecimalString('0.1501'),
        isFalse,
      );
    });
  });

  group('Money.toDisplayString', () {
    test('formats with currency symbol', () {
      final money = Money.fromDecimalString('12.4500');
      expect(money.toDisplayString(), '€12.45');
    });

    test('trims trailing zeros', () {
      final money = Money.fromDecimalString('8.2500');
      expect(money.toDisplayString(), '€8.25');
    });

    test('shows zero correctly', () {
      final money = Money.fromDecimalString('0.0000');
      expect(money.toDisplayString(), '€0');
    });

    test('uses custom currency symbol', () {
      final money = Money.fromDecimalString('5.0000');
      expect(money.toDisplayString(currencySymbol: '\$'), '\$5');
    });

    test('shows full precision when needed', () {
      final money = Money.fromDecimalString('0.0079');
      expect(money.toDisplayString(), '€0.0079');
    });
  });

  group('Money negative values', () {
    test('parses "-5.5000" correctly', () {
      final money = Money.fromDecimalString('-5.5000');
      expect(money.toString(), '-5.5000');
    });

    test('parses "-0.0079" correctly', () {
      final money = Money.fromDecimalString('-0.0079');
      expect(money.toString(), '-0.0079');
    });

    test('negative money displays correctly', () {
      final money = Money.fromDecimalString('-5.5000');
      expect(money.toDisplayString(), '€-5.5');
    });

    test('negative + positive arithmetic', () {
      final a = Money.fromDecimalString('-5.5000');
      final b = Money.fromDecimalString('3.2500');
      expect((a + b).toString(), '-2.2500');
    });
  });

  group('Money edge cases', () {
    test('large numbers', () {
      final money = Money.fromDecimalString('999999.9999');
      expect(money.toString(), '999999.9999');
    });

    test('repeated addition is exact', () {
      var total = Money.zero();
      final cost = Money.fromDecimalString('0.0079');
      for (var i = 0; i < 1000; i++) {
        total = total + cost;
      }
      expect(total.toString(), '7.9000');
    });

    test('round-trip from string', () {
      const values = ['0.0000', '0.0079', '0.1500', '12.4500', '999.9999'];
      for (final v in values) {
        expect(Money.fromDecimalString(v).toString(), v);
      }
    });
  });
}
