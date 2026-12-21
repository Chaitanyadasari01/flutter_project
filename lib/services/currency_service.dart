import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../models/currency_rate.dart';

class CurrencyResult {
  final CurrencyRate? rate;
  final String? errorMessage;
  final bool isSuccess;

  CurrencyResult.success(this.rate)
      : isSuccess = true,
        errorMessage = null;

  CurrencyResult.failure(this.errorMessage)
      : isSuccess = false,
        rate = null;
}

class CurrencyService {
  static const String _baseUrl = 'https://api.frankfurter.dev/v2/rate';
  static const Duration _timeout = Duration(seconds: 10);

  static const Map<String, String> supportedCurrencies = {
    'USD': 'US Dollar (\$)',
    'INR': 'Indian Rupee (₹)',
    'EUR': 'Euro (€)',
    'GBP': 'British Pound (£)',
    'JPY': 'Japanese Yen (¥)',
    'CAD': 'Canadian Dollar (C\$)',
    'AUD': 'Australian Dollar (A\$)',
    'SGD': 'Singapore Dollar (S\$)',
    'CHF': 'Swiss Franc (CHF)',
  };

  /// Fetches the reference exchange rate for [base] to [quote].
  /// Example: https://api.frankfurter.dev/v2/rate/usd/inr
  Future<CurrencyResult> fetchRate({
    required String base,
    required String quote,
  }) async {
    final cleanBase = base.trim().toLowerCase();
    final cleanQuote = quote.trim().toLowerCase();

    if (cleanBase == cleanQuote) {
      return CurrencyResult.success(
        CurrencyRate(
          date: DateTime.now().toIso8601String().substring(0, 10),
          base: base.toUpperCase(),
          quote: quote.toUpperCase(),
          rate: 1.0,
        ),
      );
    }

    final uri = Uri.parse('$_baseUrl/$cleanBase/$cleanQuote');

    try {
      final response = await http.get(uri).timeout(_timeout);

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        final rate = CurrencyRate.fromJson(data);
        return CurrencyResult.success(rate);
      } else if (response.statusCode == 404) {
        return CurrencyResult.failure(
          'Currency pair $base/$quote is currently not supported by the reference bank.',
        );
      } else {
        return CurrencyResult.failure(
          'Server returned HTTP ${response.statusCode}. Please try again shortly.',
        );
      }
    } on SocketException {
      return CurrencyResult.failure(
        'Unable to connect to currency server. Please verify your internet connection.',
      );
    } on TimeoutException {
      return CurrencyResult.failure(
        'Request timed out. The Frankfurter currency server took too long to respond.',
      );
    } on FormatException {
      return CurrencyResult.failure(
        'Received unexpected response data format from the currency provider.',
      );
    } catch (e) {
      return CurrencyResult.failure(
        'Network error: ${e.toString().replaceAll('Exception:', '').trim()}',
      );
    }
  }
}
