import 'package:flutter_test/flutter_test.dart';
import 'package:expense_ease/models/transaction.dart';
import 'package:expense_ease/providers/expense_provider.dart';

void main() {
  group('ExpenseProvider Unit Tests', () {
    late ExpenseProvider provider;

    setUp(() {
      provider = ExpenseProvider();
    });

    test('Initial demo data loads and calculates totals accurately', () {
      expect(provider.transactions.isNotEmpty, true);
      expect(provider.totalIncome, greaterThan(0.0));
      expect(provider.totalExpenses, greaterThan(0.0));
      expect(provider.netBalance,
          equals(provider.totalIncome - provider.totalExpenses));
    });

    test('Adding an expense increases total expenses and reduces net balance',
        () async {
      final initialExpense = provider.totalExpenses;
      final initialBalance = provider.netBalance;

      final newExpense = ExpenseTransaction(
        id: 'test_exp_1',
        title: 'Cafeteria Coffee',
        amount: 150.0,
        date: DateTime.now(),
        category: 'Food & Dining',
        type: TransactionType.expense,
      );

      await provider.addTransaction(newExpense);

      expect(provider.totalExpenses, equals(initialExpense + 150.0));
      expect(provider.netBalance, equals(initialBalance - 150.0));
    });

    test('Adding an income increases total income and increases net balance',
        () async {
      final initialIncome = provider.totalIncome;
      final initialBalance = provider.netBalance;

      final newIncome = ExpenseTransaction(
        id: 'test_inc_1',
        title: 'Hackathon Prize',
        amount: 5000.0,
        date: DateTime.now(),
        category: 'Salary',
        type: TransactionType.income,
      );

      await provider.addTransaction(newIncome);

      expect(provider.totalIncome, equals(initialIncome + 5000.0));
      expect(provider.netBalance, equals(initialBalance + 5000.0));
    });

    test('Deleting a transaction properly updates calculations', () async {
      final testItem = ExpenseTransaction(
        id: 'del_tx_99',
        title: 'Delete Target',
        amount: 200.0,
        date: DateTime.now(),
        category: 'Shopping',
        type: TransactionType.expense,
      );

      await provider.addTransaction(testItem);
      final expenseBeforeDelete = provider.totalExpenses;

      await provider.deleteTransaction('del_tx_99');

      expect(provider.totalExpenses, equals(expenseBeforeDelete - 200.0));
      expect(provider.transactions.any((t) => t.id == 'del_tx_99'), false);
    });

    test('Search and filter chips filter transactions correctly', () {
      provider.setTypeFilter('Income');
      for (final tx in provider.filteredTransactions) {
        expect(tx.isIncome, true);
      }

      provider.setTypeFilter('Expense');
      for (final tx in provider.filteredTransactions) {
        expect(tx.isExpense, true);
      }

      provider.setTypeFilter('All');
      provider.setSearchQuery('Internship');
      for (final tx in provider.filteredTransactions) {
        expect(
          tx.title.toLowerCase().contains('internship') ||
              tx.category.toLowerCase().contains('internship') ||
              (tx.notes ?? '').toLowerCase().contains('internship'),
          true,
        );
      }
    });

    test('Category totals correctly aggregate expenses by category', () {
      final totals = provider.categoryTotals;
      expect(totals, isA<Map<String, double>>());

      double manualSum = 0.0;
      for (final val in totals.values) {
        manualSum += val;
      }
      expect(manualSum, closeTo(provider.totalExpenses, 0.01));
    });
  });
}
