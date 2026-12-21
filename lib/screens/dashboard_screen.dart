import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/expense_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/summary_card.dart';
import '../widgets/spending_pie_chart.dart';
import '../widgets/transaction_tile.dart';

class DashboardScreen extends StatelessWidget {
  final ValueChanged<int> onNavigateToTab;

  const DashboardScreen({
    super.key,
    required this.onNavigateToTab,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Consumer<ExpenseProvider>(
      builder: (context, provider, child) {
        final symbol = provider.currencySymbol;
        final balance = provider.netBalance;
        final income = provider.totalIncome;
        final expense = provider.totalExpenses;
        final savingsRate = provider.savingsRate;
        final recentTransactions = provider.recentTransactions;

        return Scaffold(
          backgroundColor: Colors.transparent,
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top Header with greeting & Quick Add action
                LayoutBuilder(
                  builder: (context, constraints) {
                    final isNarrow = constraints.maxWidth < 600;
                    return Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: isNarrow
                          ? CrossAxisAlignment.start
                          : CrossAxisAlignment.center,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Financial Dashboard',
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
                                'Welcome back. Here is your cash flow and expense overview.',
                                style: TextStyle(
                                  fontSize: 13,
                                  color: isDark
                                      ? AppTheme.darkTextSecondary
                                      : AppTheme.lightTextSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        ElevatedButton.icon(
                          onPressed: () =>
                              onNavigateToTab(2), // Switch to Add screen
                          icon: const Icon(Icons.add_rounded, size: 18),
                          label: const Text('Add Transaction'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppTheme.primaryGreen,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 18,
                              vertical: 12,
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),

                const SizedBox(height: 24),

                // KPI Summary Cards (Balance, Income, Expenses)
                LayoutBuilder(
                  builder: (context, constraints) {
                    if (constraints.maxWidth > 850) {
                      return Row(
                        children: [
                          Expanded(
                            child: SummaryCard(
                              title: 'NET BALANCE',
                              amount: '$symbol${balance.toStringAsFixed(2)}',
                              icon: Icons.account_balance_rounded,
                              accentColor: balance >= 0
                                  ? AppTheme.primaryGreen
                                  : AppTheme.expenseRose,
                              subtitle:
                                  'Savings Rate: ${savingsRate.toStringAsFixed(1)}%',
                              animationDelayIndex: 0,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: SummaryCard(
                              title: 'TOTAL INCOME',
                              amount: '$symbol${income.toStringAsFixed(2)}',
                              icon: Icons.trending_up_rounded,
                              accentColor: AppTheme.primaryGreen,
                              subtitle: 'Active inflows',
                              animationDelayIndex: 1,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: SummaryCard(
                              title: 'TOTAL EXPENSES',
                              amount: '$symbol${expense.toStringAsFixed(2)}',
                              icon: Icons.trending_down_rounded,
                              accentColor: AppTheme.expenseRose,
                              subtitle: 'Total recorded outflows',
                              animationDelayIndex: 2,
                            ),
                          ),
                        ],
                      );
                    } else {
                      // Stacked cards on narrow screens
                      return Column(
                        children: [
                          SummaryCard(
                            title: 'NET BALANCE',
                            amount: '$symbol${balance.toStringAsFixed(2)}',
                            icon: Icons.account_balance_rounded,
                            accentColor: balance >= 0
                                ? AppTheme.primaryGreen
                                : AppTheme.expenseRose,
                            subtitle:
                                'Savings Rate: ${savingsRate.toStringAsFixed(1)}%',
                            animationDelayIndex: 0,
                          ),
                          const SizedBox(height: 12),
                          SummaryCard(
                            title: 'TOTAL INCOME',
                            amount: '$symbol${income.toStringAsFixed(2)}',
                            icon: Icons.trending_up_rounded,
                            accentColor: AppTheme.primaryGreen,
                            subtitle: 'Active inflows',
                            animationDelayIndex: 1,
                          ),
                          const SizedBox(height: 12),
                          SummaryCard(
                            title: 'TOTAL EXPENSES',
                            amount: '$symbol${expense.toStringAsFixed(2)}',
                            icon: Icons.trending_down_rounded,
                            accentColor: AppTheme.expenseRose,
                            subtitle: 'Total recorded outflows',
                            animationDelayIndex: 2,
                          ),
                        ],
                      );
                    }
                  },
                ),

                const SizedBox(height: 28),

                // Main Content: Chart & Recent Transactions
                LayoutBuilder(
                  builder: (context, constraints) {
                    if (constraints.maxWidth > 950) {
                      return Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Spending breakdown chart card
                          Expanded(
                            flex: 5,
                            child: _buildChartSection(
                              context,
                              isDark,
                              provider.categoryTotals,
                              expense,
                              symbol,
                            ),
                          ),
                          const SizedBox(width: 20),
                          // Recent transactions list
                          Expanded(
                            flex: 6,
                            child: _buildRecentTransactionsSection(
                              context,
                              isDark,
                              recentTransactions,
                            ),
                          ),
                        ],
                      );
                    } else {
                      return Column(
                        children: [
                          _buildChartSection(
                            context,
                            isDark,
                            provider.categoryTotals,
                            expense,
                            symbol,
                          ),
                          const SizedBox(height: 24),
                          _buildRecentTransactionsSection(
                            context,
                            isDark,
                            recentTransactions,
                          ),
                        ],
                      );
                    }
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildChartSection(
    BuildContext context,
    bool isDark,
    Map<String, double> categoryTotals,
    double totalExpense,
    String symbol,
  ) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: isDark ? AppTheme.darkCardSurface : AppTheme.lightCardSurface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? AppTheme.darkBorder : AppTheme.lightBorder,
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Spending Breakdown',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: isDark
                      ? AppTheme.darkTextPrimary
                      : AppTheme.lightTextPrimary,
                ),
              ),
              IconButton(
                icon: const Icon(Icons.arrow_forward_rounded, size: 18),
                tooltip: 'Go to Insights',
                onPressed: () => onNavigateToTab(3),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            'Proportional expense categorization',
            style: TextStyle(
              fontSize: 12,
              color: isDark
                  ? AppTheme.darkTextSecondary
                  : AppTheme.lightTextSecondary,
            ),
          ),
          const SizedBox(height: 20),
          SpendingPieChart(
            categoryTotals: categoryTotals,
            totalExpense: totalExpense,
            currencySymbol: symbol,
          ),
        ],
      ),
    );
  }

  Widget _buildRecentTransactionsSection(
    BuildContext context,
    bool isDark,
    List<dynamic> recentTransactions,
  ) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: isDark ? AppTheme.darkCardSurface : AppTheme.lightCardSurface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? AppTheme.darkBorder : AppTheme.lightBorder,
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Recent Transactions',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: isDark
                      ? AppTheme.darkTextPrimary
                      : AppTheme.lightTextPrimary,
                ),
              ),
              TextButton(
                onPressed: () => onNavigateToTab(1), // Go to all transactions
                child: const Text('View All'),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (recentTransactions.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 36),
              child: Center(
                child: Text(
                  'No transactions recorded yet.',
                  style: TextStyle(
                    color: isDark
                        ? AppTheme.darkTextSecondary
                        : AppTheme.lightTextSecondary,
                  ),
                ),
              ),
            )
          else
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: recentTransactions.length,
              itemBuilder: (context, index) {
                final transaction = recentTransactions[index];
                return TransactionTile(
                  transaction: transaction,
                  showDeleteButton: false, // Cleaner preview on dashboard
                );
              },
            ),
        ],
      ),
    );
  }
}
