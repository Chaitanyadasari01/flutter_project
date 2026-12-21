import 'package:flutter/material.dart';

enum TransactionType {
  income,
  expense;

  String get displayName =>
      this == TransactionType.income ? 'Income' : 'Expense';
}

class ExpenseTransaction {
  final String id;
  final String title;
  final double amount;
  final DateTime date;
  final String category;
  final TransactionType type;
  final String? notes;

  const ExpenseTransaction({
    required this.id,
    required this.title,
    required this.amount,
    required this.date,
    required this.category,
    required this.type,
    this.notes,
  });

  bool get isIncome => type == TransactionType.income;
  bool get isExpense => type == TransactionType.expense;

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'amount': amount,
      'date': date.toIso8601String(),
      'category': category,
      'type': type.name,
      'notes': notes,
    };
  }

  factory ExpenseTransaction.fromJson(Map<String, dynamic> json) {
    return ExpenseTransaction(
      id: json['id'] as String,
      title: json['title'] as String,
      amount: (json['amount'] as num).toDouble(),
      date: DateTime.parse(json['date'] as String),
      category: json['category'] as String,
      type: json['type'] == 'income'
          ? TransactionType.income
          : TransactionType.expense,
      notes: json['notes'] as String?,
    );
  }

  ExpenseTransaction copyWith({
    String? id,
    String? title,
    double? amount,
    DateTime? date,
    String? category,
    TransactionType? type,
    String? notes,
  }) {
    return ExpenseTransaction(
      id: id ?? this.id,
      title: title ?? this.title,
      amount: amount ?? this.amount,
      date: date ?? this.date,
      category: category ?? this.category,
      type: type ?? this.type,
      notes: notes ?? this.notes,
    );
  }

  /// Default predefined categories with associated icons and colors
  static const List<String> expenseCategories = [
    'Food & Dining',
    'Transportation',
    'Shopping',
    'Bills & Utilities',
    'Entertainment',
    'Health & Medical',
    'Education',
    'Other Expense',
  ];

  static const List<String> incomeCategories = [
    'Salary',
    'Freelance',
    'Investments',
    'Pocket Money',
    'Gift',
    'Other Income',
  ];

  static IconData getCategoryIcon(String category) {
    switch (category) {
      case 'Food & Dining':
        return Icons.restaurant_rounded;
      case 'Transportation':
        return Icons.directions_subway_rounded;
      case 'Shopping':
        return Icons.shopping_bag_rounded;
      case 'Bills & Utilities':
        return Icons.receipt_long_rounded;
      case 'Entertainment':
        return Icons.movie_filter_rounded;
      case 'Health & Medical':
        return Icons.medical_services_rounded;
      case 'Education':
        return Icons.school_rounded;
      case 'Salary':
        return Icons.account_balance_wallet_rounded;
      case 'Freelance':
        return Icons.laptop_mac_rounded;
      case 'Investments':
        return Icons.trending_up_rounded;
      case 'Pocket Money':
      case 'Gift':
        return Icons.card_giftcard_rounded;
      default:
        return Icons.category_rounded;
    }
  }

  static Color getCategoryColor(String category) {
    switch (category) {
      case 'Food & Dining':
        return const Color(0xFFF59E0B); // Amber
      case 'Transportation':
        return const Color(0xFF3B82F6); // Blue
      case 'Shopping':
        return const Color(0xFFEC4899); // Pink
      case 'Bills & Utilities':
        return const Color(0xFF8B5CF6); // Purple
      case 'Entertainment':
        return const Color(0xFF6366F1); // Indigo
      case 'Health & Medical':
        return const Color(0xFFEF4444); // Red
      case 'Education':
        return const Color(0xFF06B6D4); // Cyan
      case 'Salary':
        return const Color(0xFF10B981); // Emerald
      case 'Freelance':
        return const Color(0xFF14B8A6); // Teal
      case 'Investments':
        return const Color(0xFF84CC16); // Lime
      case 'Pocket Money':
      case 'Gift':
        return const Color(0xFFA855F7); // Purple
      default:
        return const Color(0xFF64748B); // Slate
    }
  }
}
