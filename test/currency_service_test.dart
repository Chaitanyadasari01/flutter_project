import 'package:flutter_test/flutter_test.dart';
import 'package:expense_ease/models/currency_rate.dart';

void main() {
  group('CurrencyRate Model Tests', () {
    test('CurrencyRate parses Frankfurter API JSON response accurately', () {
      final jsonResponse = {
        'date': '2026-10-27',
        'base': 'USD',
        'quote': 'INR',
        'rate': 95.11,
      };

      final currencyRate = CurrencyRate.fromJson(jsonResponse);

      expect(currencyRate.date, equals('2026-10-27'));
      expect(currencyRate.base, equals('USD'));
      expect(currencyRate.quote, equals('INR'));
      expect(currencyRate.rate, equals(95.11));
    });

    test('CurrencyRate converts amounts correctly', () {
      const rate = CurrencyRate(
        date: '2026-10-27',
        base: 'USD',
        quote: 'INR',
        rate: 95.11,
      );

      final converted100 = rate.convert(100.0);
      expect(converted100, closeTo(9511.0, 0.001));

      final converted1 = rate.convert(1.0);
      expect(converted1, equals(95.11));
    });
  });
}
