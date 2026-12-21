import 'package:flutter/foundation.dart';
import '../models/transaction.dart';
import '../services/storage_service.dart';

class ExpenseProvider extends ChangeNotifier {
  final StorageService _storageService;

  List<ExpenseTransaction> _transactions = [];
  String _searchQuery = '';
  String _selectedTypeFilter = 'All'; // 'All', 'Income', 'Expense'
  String _selectedCategoryFilter = 'All';
  String _currencyCode = 'INR';
  String _currencySymbol = '₹';
  bool _isLoading = false;

  ExpenseProvider({StorageService? storageService})
      : _storageService = storageService ?? StorageService() {
    _initializeData();
  }

  // --- Getters ---
  List<ExpenseTransaction> get transactions => List.unmodifiable(_transactions);
  String get searchQuery => _searchQuery;
  String get selectedTypeFilter => _selectedTypeFilter;
  String get selectedCategoryFilter => _selectedCategoryFilter;
  String get currencyCode => _currencyCode;
  String get currencySymbol => _currencySymbol;
  bool get isLoading => _isLoading;
  bool get isStoragePersistent => _storageService.isPersistent;

  /// Returns transactions sorted by date descending
  List<ExpenseTransaction> get sortedTransactions {
    final list = List<ExpenseTransaction>.from(_transactions);
    list.sort((a, b) => b.date.compareTo(a.date));
    return list;
  }

  /// Recent 5 transactions for dashboard display
  List<ExpenseTransaction> get recentTransactions {
    final sorted = sortedTransactions;
    return sorted.take(5).toList();
  }

  /// Filtered transactions based on search query, type, and category
  List<ExpenseTransaction> get filteredTransactions {
    return sortedTransactions.where((item) {
      // Type Filter
      if (_selectedTypeFilter == 'Income' && !item.isIncome) return false;
      if (_selectedTypeFilter == 'Expense' && !item.isExpense) return false;

      // Category Filter
      if (_selectedCategoryFilter != 'All' &&
          item.category != _selectedCategoryFilter) {
        return false;
      }

      // Search Query Filter
      if (_searchQuery.isNotEmpty) {
        final query = _searchQuery.toLowerCase();
        final matchTitle = item.title.toLowerCase().contains(query);
        final matchCategory = item.category.toLowerCase().contains(query);
        final matchNotes = (item.notes ?? '').toLowerCase().contains(query);
        final matchAmount = item.amount.toString().contains(query);
        if (!matchTitle && !matchCategory && !matchNotes && !matchAmount) {
          return false;
        }
      }

      return true;
    }).toList();
  }

  /// Total income computed dynamically
  double get totalIncome {
    return _transactions
        .where((t) => t.isIncome)
        .fold(0.0, (sum, t) => sum + t.amount);
  }

  /// Total expenses computed dynamically
  double get totalExpenses {
    return _transactions
        .where((t) => t.isExpense)
        .fold(0.0, (sum, t) => sum + t.amount);
  }

  /// Net balance = Income - Expenses
  double get netBalance => totalIncome - totalExpenses;

  /// Savings rate percentage = (Income - Expense) / Income * 100
  double get savingsRate {
    if (totalIncome <= 0) return 0.0;
    final rate = ((totalIncome - totalExpenses) / totalIncome) * 100;
    return rate.clamp(-100.0, 100.0);
  }

  /// Expense breakdown grouped by category
  Map<String, double> get categoryTotals {
    final Map<String, double> totals = {};
    for (final t in _transactions) {
      if (t.isExpense) {
        totals[t.category] = (totals[t.category] ?? 0.0) + t.amount;
      }
    }
    return totals;
  }

  /// Income breakdown grouped by category
  Map<String, double> get incomeCategoryTotals {
    final Map<String, double> totals = {};
    for (final t in _transactions) {
      if (t.isIncome) {
        totals[t.category] = (totals[t.category] ?? 0.0) + t.amount;
      }
    }
    return totals;
  }

  /// Highest spending category name and amount
  MapEntry<String, double>? get highestExpenseCategory {
    final totals = categoryTotals;
    if (totals.isEmpty) return null;
    return totals.entries.reduce((a, b) => a.value > b.value ? a : b);
  }

  // --- Actions ---

  Future<void> _initializeData() async {
    _isLoading = true;
    notifyListeners();

    final savedCurrency = await _storageService.loadCurrency();
    if (savedCurrency != null) {
      _applyCurrencyCode(savedCurrency);
    }

    final savedTransactions = await _storageService.loadTransactions();
    if (savedTransactions != null && savedTransactions.isNotEmpty) {
      _transactions = savedTransactions;
    } else {
      _transactions = _generateDemoTransactions();
      await _storageService.saveTransactions(_transactions);
    }

    _isLoading = false;
    notifyListeners();
  }

  void setSearchQuery(String query) {
    if (_searchQuery != query) {
      _searchQuery = query;
      notifyListeners();
    }
  }

  void setTypeFilter(String filter) {
    if (_selectedTypeFilter != filter) {
      _selectedTypeFilter = filter;
      notifyListeners();
    }
  }

  void setCategoryFilter(String category) {
    if (_selectedCategoryFilter != category) {
      _selectedCategoryFilter = category;
      notifyListeners();
    }
  }

  void setCurrency(String code, String symbol) {
    _currencyCode = code;
    _currencySymbol = symbol;
    _storageService.saveCurrency(code);
    notifyListeners();
  }

  void _applyCurrencyCode(String code) {
    _currencyCode = code;
    switch (code) {
      case 'USD':
        _currencySymbol = '\$';
        break;
      case 'EUR':
        _currencySymbol = '€';
        break;
      case 'GBP':
        _currencySymbol = '£';
        break;
      case 'JPY':
        _currencySymbol = '¥';
        break;
      default:
        _currencySymbol = '₹';
    }
  }

  Future<void> addTransaction(ExpenseTransaction transaction) async {
    _transactions.add(transaction);
    notifyListeners();
    await _storageService.saveTransactions(_transactions);
  }

  Future<void> deleteTransaction(String id) async {
    _transactions.removeWhere((t) => t.id == id);
    notifyListeners();
    await _storageService.saveTransactions(_transactions);
  }

  Future<void> resetToDemoData() async {
    _transactions = _generateDemoTransactions();
    _searchQuery = '';
    _selectedTypeFilter = 'All';
    _selectedCategoryFilter = 'All';
    notifyListeners();
    await _storageService.saveTransactions(_transactions);
  }

  /// Sensible, realistic demo data for college viva demo
  List<ExpenseTransaction> _generateDemoTransactions() {
    final now = DateTime.now();
    return [
      ExpenseTransaction(
        id: 'tx_1',
        title: 'Monthly Tech Internship Stipend',
        amount: 25000.0,
        date: now.subtract(const Duration(days: 1)),
        category: 'Salary',
        type: TransactionType.income,
        notes: 'Credited for software engineering internship',
      ),
      ExpenseTransaction(
        id: 'tx_2',
        title: 'College Semester Textbooks & Notes',
        amount: 1450.0,
        date: now.subtract(const Duration(days: 2)),
        category: 'Education',
        type: TransactionType.expense,
        notes: 'Algorithms & Database reference books',
      ),
      ExpenseTransaction(
        id: 'tx_3',
        title: 'Hostel Cafeteria & Snacks',
        amount: 580.0,
        date: now.subtract(const Duration(days: 3)),
        category: 'Food & Dining',
        type: TransactionType.expense,
        notes: 'Lunch with project team',
      ),
      ExpenseTransaction(
        id: 'tx_4',
        title: 'Freelance UI/UX Dashboard Design',
        amount: 8500.0,
        date: now.subtract(const Duration(days: 4)),
        category: 'Freelance',
        type: TransactionType.income,
        notes: 'Figma to Flutter prototype client delivery',
      ),
      ExpenseTransaction(
        id: 'tx_5',
        title: 'Monthly Broadband Fiber Bill',
        amount: 999.0,
        date: now.subtract(const Duration(days: 5)),
        category: 'Bills & Utilities',
        type: TransactionType.expense,
        notes: 'High speed internet connection',
      ),
      ExpenseTransaction(
        id: 'tx_6',
        title: 'Campus Metro & Bus Travel Pass',
        amount: 650.0,
        date: now.subtract(const Duration(days: 7)),
        category: 'Transportation',
        type: TransactionType.expense,
        notes: 'Monthly public transit recharge',
      ),
      ExpenseTransaction(
        id: 'tx_7',
        title: 'Weekend Cinema & Entertainment',
        amount: 820.0,
        date: now.subtract(const Duration(days: 9)),
        category: 'Entertainment',
        type: TransactionType.expense,
        notes: 'IMAX movie with friends',
      ),
      ExpenseTransaction(
        id: 'tx_8',
        title: 'Ergonomic Mouse & Laptop Stand',
        amount: 1890.0,
        date: now.subtract(const Duration(days: 11)),
        category: 'Shopping',
        type: TransactionType.expense,
        notes: 'Study desk accessories',
      ),
    ];
  }
}
