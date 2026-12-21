import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../models/transaction.dart';
import '../providers/expense_provider.dart';
import '../theme/app_theme.dart';

class AddTransactionScreen extends StatefulWidget {
  final ValueChanged<int>? onNavigateToTab;

  const AddTransactionScreen({super.key, this.onNavigateToTab});

  @override
  State<AddTransactionScreen> createState() => _AddTransactionScreenState();
}

class _AddTransactionScreenState extends State<AddTransactionScreen> {
  final _formKey = GlobalKey<FormState>();

  final _titleController = TextEditingController();
  final _amountController = TextEditingController();
  final _notesController = TextEditingController();

  TransactionType _selectedType = TransactionType.expense;
  String? _selectedCategory;
  DateTime _selectedDate = DateTime.now();

  @override
  void initState() {
    super.initState();
    _selectedCategory = ExpenseTransaction.expenseCategories.first;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _amountController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _onTypeChanged(TransactionType type) {
    setState(() {
      _selectedType = type;
      _selectedCategory = type == TransactionType.expense
          ? ExpenseTransaction.expenseCategories.first
          : ExpenseTransaction.incomeCategories.first;
    });
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  Future<void> _submitForm() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final title = _titleController.text.trim();
    final amount = double.parse(_amountController.text.trim());
    final notes = _notesController.text.trim();

    final newTransaction = ExpenseTransaction(
      id: 'tx_${DateTime.now().millisecondsSinceEpoch}',
      title: title,
      amount: amount,
      date: _selectedDate,
      category: _selectedCategory!,
      type: _selectedType,
      notes: notes.isNotEmpty ? notes : null,
    );

    final provider = Provider.of<ExpenseProvider>(context, listen: false);
    await provider.addTransaction(newTransaction);

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.check_circle_rounded,
                color: Colors.white, size: 20),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                'Added "$title" (${provider.currencySymbol}${amount.toStringAsFixed(2)})',
              ),
            ),
          ],
        ),
        backgroundColor: AppTheme.primaryGreenDark,
        duration: const Duration(seconds: 3),
      ),
    );

    // Reset fields
    _titleController.clear();
    _amountController.clear();
    _notesController.clear();
    setState(() {
      _selectedDate = DateTime.now();
      _selectedCategory = _selectedType == TransactionType.expense
          ? ExpenseTransaction.expenseCategories.first
          : ExpenseTransaction.incomeCategories.first;
    });

    // Optionally navigate to Dashboard or Transactions
    if (widget.onNavigateToTab != null) {
      widget
          .onNavigateToTab!(1); // Go to transactions view to see the new entry
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final categories = _selectedType == TransactionType.expense
        ? ExpenseTransaction.expenseCategories
        : ExpenseTransaction.incomeCategories;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 680),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header
                Text(
                  'Record Transaction',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: isDark
                        ? AppTheme.darkTextPrimary
                        : AppTheme.lightTextPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Add an income inflow or expense outflow with validated inputs.',
                  style: TextStyle(
                    fontSize: 13,
                    color: isDark
                        ? AppTheme.darkTextSecondary
                        : AppTheme.lightTextSecondary,
                  ),
                ),

                const SizedBox(height: 24),

                // Form Card
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: isDark
                        ? AppTheme.darkCardSurface
                        : AppTheme.lightCardSurface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color:
                          isDark ? AppTheme.darkBorder : AppTheme.lightBorder,
                    ),
                  ),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Type selector SegmentedButton
                        const Text(
                          'Transaction Type *',
                          style: TextStyle(
                              fontSize: 13, fontWeight: FontWeight.w600),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Expanded(
                              child: InkWell(
                                onTap: () =>
                                    _onTypeChanged(TransactionType.expense),
                                borderRadius: BorderRadius.circular(12),
                                child: Container(
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 12),
                                  decoration: BoxDecoration(
                                    color: _selectedType ==
                                            TransactionType.expense
                                        ? AppTheme.expenseRose.withValues(alpha: 0.15)
                                        : (isDark
                                            ? const Color(0xFF131D2E)
                                            : const Color(0xFFF1F5F9)),
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: _selectedType ==
                                              TransactionType.expense
                                          ? AppTheme.expenseRose
                                          : (isDark
                                              ? AppTheme.darkBorder
                                              : AppTheme.lightBorder),
                                      width: _selectedType ==
                                              TransactionType.expense
                                          ? 2
                                          : 1,
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(
                                        Icons.arrow_downward_rounded,
                                        size: 18,
                                        color: _selectedType ==
                                                TransactionType.expense
                                            ? AppTheme.expenseRose
                                            : (isDark
                                                ? AppTheme.darkTextSecondary
                                                : AppTheme.lightTextSecondary),
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        'Expense',
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          color: _selectedType ==
                                                  TransactionType.expense
                                              ? AppTheme.expenseRose
                                              : (isDark
                                                  ? AppTheme.darkTextSecondary
                                                  : AppTheme
                                                      .lightTextSecondary),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: InkWell(
                                onTap: () =>
                                    _onTypeChanged(TransactionType.income),
                                borderRadius: BorderRadius.circular(12),
                                child: Container(
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 12),
                                  decoration: BoxDecoration(
                                    color:
                                        _selectedType == TransactionType.income
                                            ? AppTheme.primaryGreen
                                                .withValues(alpha: 0.15)
                                            : (isDark
                                                ? const Color(0xFF131D2E)
                                                : const Color(0xFFF1F5F9)),
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: _selectedType ==
                                              TransactionType.income
                                          ? AppTheme.primaryGreen
                                          : (isDark
                                              ? AppTheme.darkBorder
                                              : AppTheme.lightBorder),
                                      width: _selectedType ==
                                              TransactionType.income
                                          ? 2
                                          : 1,
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(
                                        Icons.arrow_upward_rounded,
                                        size: 18,
                                        color: _selectedType ==
                                                TransactionType.income
                                            ? AppTheme.primaryGreen
                                            : (isDark
                                                ? AppTheme.darkTextSecondary
                                                : AppTheme.lightTextSecondary),
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        'Income',
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          color: _selectedType ==
                                                  TransactionType.income
                                              ? AppTheme.primaryGreen
                                              : (isDark
                                                  ? AppTheme.darkTextSecondary
                                                  : AppTheme
                                                      .lightTextSecondary),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 20),

                        // Title Field
                        const Text(
                          'Transaction Title *',
                          style: TextStyle(
                              fontSize: 13, fontWeight: FontWeight.w600),
                        ),
                        const SizedBox(height: 6),
                        TextFormField(
                          controller: _titleController,
                          decoration: const InputDecoration(
                            hintText:
                                'e.g. Grocery shopping, Freelance stipend',
                            prefixIcon: Icon(Icons.edit_note_rounded),
                          ),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Please enter a title for this record';
                            }
                            if (value.trim().length < 2) {
                              return 'Title must be at least 2 characters long';
                            }
                            return null;
                          },
                        ),

                        const SizedBox(height: 20),

                        // Amount Field
                        const Text(
                          'Amount *',
                          style: TextStyle(
                              fontSize: 13, fontWeight: FontWeight.w600),
                        ),
                        const SizedBox(height: 6),
                        Consumer<ExpenseProvider>(
                          builder: (context, provider, child) {
                            return TextFormField(
                              controller: _amountController,
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                      decimal: true),
                              decoration: InputDecoration(
                                hintText: '0.00',
                                prefixIcon: Padding(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 14),
                                  child: Text(
                                    provider.currencySymbol,
                                    style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                      color: AppTheme.primaryGreen,
                                    ),
                                  ),
                                ),
                                prefixIconConstraints: const BoxConstraints(
                                  minWidth: 0,
                                  minHeight: 0,
                                ),
                              ),
                              validator: (value) {
                                if (value == null || value.trim().isEmpty) {
                                  return 'Please enter an amount';
                                }
                                final parsed = double.tryParse(value.trim());
                                if (parsed == null) {
                                  return 'Please enter a valid numeric amount';
                                }
                                if (parsed <= 0) {
                                  return 'Amount must be strictly greater than 0';
                                }
                                return null;
                              },
                            );
                          },
                        ),

                        const SizedBox(height: 20),

                        // Category Dropdown
                        const Text(
                          'Category *',
                          style: TextStyle(
                              fontSize: 13, fontWeight: FontWeight.w600),
                        ),
                        const SizedBox(height: 6),
                        DropdownButtonFormField<String>(
                          initialValue: _selectedCategory,
                          decoration: const InputDecoration(
                            prefixIcon: Icon(Icons.category_rounded),
                          ),
                          items: categories.map((cat) {
                            final icon =
                                ExpenseTransaction.getCategoryIcon(cat);
                            final color =
                                ExpenseTransaction.getCategoryColor(cat);
                            return DropdownMenuItem<String>(
                              value: cat,
                              child: Row(
                                children: [
                                  Icon(icon, size: 18, color: color),
                                  const SizedBox(width: 10),
                                  Text(cat,
                                      style: const TextStyle(fontSize: 14)),
                                ],
                              ),
                            );
                          }).toList(),
                          onChanged: (val) {
                            setState(() {
                              _selectedCategory = val;
                            });
                          },
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Please select a category';
                            }
                            return null;
                          },
                        ),

                        const SizedBox(height: 20),

                        // Date Picker Field
                        const Text(
                          'Date *',
                          style: TextStyle(
                              fontSize: 13, fontWeight: FontWeight.w600),
                        ),
                        const SizedBox(height: 6),
                        InkWell(
                          onTap: _pickDate,
                          borderRadius: BorderRadius.circular(12),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 14),
                            decoration: BoxDecoration(
                              color: isDark
                                  ? const Color(0xFF131D2E)
                                  : const Color(0xFFF1F5F9),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: isDark
                                    ? AppTheme.darkBorder
                                    : AppTheme.lightBorder,
                              ),
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.calendar_today_rounded,
                                    size: 18),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    DateFormat('MMMM dd, yyyy')
                                        .format(_selectedDate),
                                    style: TextStyle(
                                      fontSize: 14,
                                      color: isDark
                                          ? AppTheme.darkTextPrimary
                                          : AppTheme.lightTextPrimary,
                                    ),
                                  ),
                                ),
                                const Icon(Icons.arrow_drop_down_rounded,
                                    size: 24),
                              ],
                            ),
                          ),
                        ),

                        const SizedBox(height: 20),

                        // Notes Field
                        const Text(
                          'Notes & Description (Optional)',
                          style: TextStyle(
                              fontSize: 13, fontWeight: FontWeight.w600),
                        ),
                        const SizedBox(height: 6),
                        TextFormField(
                          controller: _notesController,
                          maxLines: 2,
                          decoration: const InputDecoration(
                            hintText: 'Additional details or memo...',
                            prefixIcon: Icon(Icons.notes_rounded),
                          ),
                        ),

                        const SizedBox(height: 28),

                        // Submit & Reset Buttons
                        Row(
                          children: [
                            Expanded(
                              child: ElevatedButton.icon(
                                onPressed: _submitForm,
                                icon: const Icon(Icons.save_rounded, size: 18),
                                label: const Text('Save Record'),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppTheme.primaryGreen,
                                  foregroundColor: Colors.white,
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 16),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            OutlinedButton(
                              onPressed: () {
                                _titleController.clear();
                                _amountController.clear();
                                _notesController.clear();
                                _formKey.currentState?.reset();
                              },
                              child: const Text('Clear Form'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
