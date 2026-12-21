import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../widgets/app_sidebar.dart';
import '../widgets/app_bottom_nav.dart';
import 'dashboard_screen.dart';
import 'transactions_screen.dart';
import 'add_transaction_screen.dart';
import 'insights_screen.dart';
import 'currency_converter_screen.dart';
import 'settings_screen.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _selectedIndex = 0;

  void _onNavigate(int index) {
    if (_selectedIndex != index) {
      setState(() {
        _selectedIndex = index;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDesktop = MediaQuery.of(context).size.width >= 850;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final screens = [
      DashboardScreen(onNavigateToTab: _onNavigate),
      TransactionsScreen(onNavigateToAdd: _onNavigate),
      AddTransactionScreen(onNavigateToTab: _onNavigate),
      const InsightsScreen(),
      const CurrencyConverterScreen(),
      const SettingsScreen(),
    ];

    return Scaffold(
      backgroundColor:
          isDark ? AppTheme.darkBackground : AppTheme.lightBackground,
      appBar: !isDesktop
          ? AppBar(
              title: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: AppTheme.primaryGreen.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(
                      Icons.account_balance_wallet_rounded,
                      color: AppTheme.primaryGreen,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 10),
                  const Text('ExpenseEase',
                      style: TextStyle(fontWeight: FontWeight.bold)),
                ],
              ),
              actions: [
                IconButton(
                  icon: const Icon(Icons.add_circle_outline_rounded),
                  tooltip: 'Add Transaction',
                  onPressed: () => _onNavigate(2),
                ),
              ],
            )
          : null,
      bottomNavigationBar: !isDesktop
          ? AppBottomNav(
              selectedIndex: _selectedIndex,
              onDestinationSelected: _onNavigate,
            )
          : null,
      body: Row(
        children: [
          if (isDesktop)
            AppSidebar(
              selectedIndex: _selectedIndex,
              onDestinationSelected: _onNavigate,
            ),
          Expanded(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 250),
              transitionBuilder: (child, animation) {
                return FadeTransition(opacity: animation, child: child);
              },
              child: KeyedSubtree(
                key: ValueKey<int>(_selectedIndex),
                child: screens[_selectedIndex],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
