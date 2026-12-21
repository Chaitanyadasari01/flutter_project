import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/transaction.dart';

class StorageService {
  static const String _transactionsKey = 'expense_ease_transactions_v1';
  static const String _themeKey = 'expense_ease_theme_v1';
  static const String _currencyKey = 'expense_ease_currency_v1';

  bool _isPersistentStorageAvailable = true;
  final Map<String, dynamic> _memoryFallback = {};

  bool get isPersistent => _isPersistentStorageAvailable;

  Future<SharedPreferences?> _getPrefs() async {
    try {
      return await SharedPreferences.getInstance();
    } catch (e) {
      debugPrint('SharedPreferences unavailable, using memory fallback: $e');
      _isPersistentStorageAvailable = false;
      return null;
    }
  }

  Future<void> saveTransactions(List<ExpenseTransaction> transactions) async {
    final jsonList = transactions.map((t) => t.toJson()).toList();
    final jsonString = jsonEncode(jsonList);

    try {
      final prefs = await _getPrefs();
      if (prefs != null) {
        await prefs.setString(_transactionsKey, jsonString);
        _isPersistentStorageAvailable = true;
        return;
      }
    } catch (e) {
      debugPrint('Error writing transactions to storage: $e');
      _isPersistentStorageAvailable = false;
    }
    _memoryFallback[_transactionsKey] = jsonString;
  }

  Future<List<ExpenseTransaction>?> loadTransactions() async {
    try {
      final prefs = await _getPrefs();
      String? jsonString;
      if (prefs != null) {
        jsonString = prefs.getString(_transactionsKey);
      } else {
        jsonString = _memoryFallback[_transactionsKey] as String?;
      }

      if (jsonString != null && jsonString.isNotEmpty) {
        final List<dynamic> decoded = jsonDecode(jsonString);
        return decoded
            .map((item) =>
                ExpenseTransaction.fromJson(item as Map<String, dynamic>))
            .toList();
      }
    } catch (e) {
      debugPrint('Error loading transactions from storage: $e');
    }
    return null;
  }

  Future<void> saveThemeMode(bool isDark) async {
    try {
      final prefs = await _getPrefs();
      if (prefs != null) {
        await prefs.setBool(_themeKey, isDark);
        return;
      }
    } catch (e) {
      debugPrint('Error saving theme: $e');
    }
    _memoryFallback[_themeKey] = isDark;
  }

  Future<bool?> loadThemeMode() async {
    try {
      final prefs = await _getPrefs();
      if (prefs != null) {
        return prefs.getBool(_themeKey);
      }
    } catch (e) {
      debugPrint('Error loading theme: $e');
    }
    return _memoryFallback[_themeKey] as bool?;
  }

  Future<void> saveCurrency(String currencyCode) async {
    try {
      final prefs = await _getPrefs();
      if (prefs != null) {
        await prefs.setString(_currencyKey, currencyCode);
        return;
      }
    } catch (e) {
      debugPrint('Error saving currency: $e');
    }
    _memoryFallback[_currencyKey] = currencyCode;
  }

  Future<String?> loadCurrency() async {
    try {
      final prefs = await _getPrefs();
      if (prefs != null) {
        return prefs.getString(_currencyKey);
      }
    } catch (e) {
      debugPrint('Error loading currency: $e');
    }
    return _memoryFallback[_currencyKey] as String?;
  }
}
