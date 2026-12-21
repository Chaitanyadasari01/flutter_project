import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/expense_provider.dart';
import '../providers/theme_provider.dart';
import '../theme/app_theme.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final themeProvider = Provider.of<ThemeProvider>(context);
    final expenseProvider = Provider.of<ExpenseProvider>(context);

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header
                Text(
                  'Application Settings',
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
                  'Configure appearance, display preferences, data resets, and examination info.',
                  style: TextStyle(
                    fontSize: 13,
                    color: isDark
                        ? AppTheme.darkTextSecondary
                        : AppTheme.lightTextSecondary,
                  ),
                ),

                const SizedBox(height: 24),

                // 1. Appearance / Theme Card
                _buildSectionHeader('APPEARANCE & THEME', isDark),
                const SizedBox(height: 8),
                Container(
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
                  child: SwitchListTile(
                    value: themeProvider.isDarkMode,
                    onChanged: (val) => themeProvider.toggleTheme(),
                    activeThumbColor: AppTheme.primaryGreen,
                    secondary: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: themeProvider.isDarkMode
                            ? const Color(0xFFFBBF24).withValues(alpha: 0.15)
                            : AppTheme.primaryGreen.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(
                        themeProvider.isDarkMode
                            ? Icons.dark_mode_rounded
                            : Icons.light_mode_rounded,
                        color: themeProvider.isDarkMode
                            ? const Color(0xFFFBBF24)
                            : AppTheme.primaryGreen,
                        size: 22,
                      ),
                    ),
                    title: const Text(
                      'Dark Mode Interface',
                      style:
                          TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                    ),
                    subtitle: Text(
                      themeProvider.isDarkMode
                          ? 'Deep indigo and navy dark theme active'
                          : 'High-contrast clean light theme active',
                      style: TextStyle(
                        fontSize: 12,
                        color: isDark
                            ? AppTheme.darkTextSecondary
                            : AppTheme.lightTextSecondary,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 24),

                // 2. Currency Display Preference
                _buildSectionHeader('DISPLAY CURRENCY PREFERENCE', isDark),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.all(16),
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
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Primary Display Currency',
                        style: TextStyle(
                            fontSize: 14, fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Select the active symbol for balances, entries, and summary charts.',
                        style: TextStyle(
                          fontSize: 12,
                          color: isDark
                              ? AppTheme.darkTextSecondary
                              : AppTheme.lightTextSecondary,
                        ),
                      ),
                      const SizedBox(height: 14),
                      Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children: [
                          _buildCurrencyChip(
                            label: 'INR (₹)',
                            code: 'INR',
                            symbol: '₹',
                            selectedCode: expenseProvider.currencyCode,
                            onSelect: () =>
                                expenseProvider.setCurrency('INR', '₹'),
                          ),
                          _buildCurrencyChip(
                            label: 'USD (\$)',
                            code: 'USD',
                            symbol: '\$',
                            selectedCode: expenseProvider.currencyCode,
                            onSelect: () =>
                                expenseProvider.setCurrency('USD', '\$'),
                          ),
                          _buildCurrencyChip(
                            label: 'EUR (€)',
                            code: 'EUR',
                            symbol: '€',
                            selectedCode: expenseProvider.currencyCode,
                            onSelect: () =>
                                expenseProvider.setCurrency('EUR', '€'),
                          ),
                          _buildCurrencyChip(
                            label: 'GBP (£)',
                            code: 'GBP',
                            symbol: '£',
                            selectedCode: expenseProvider.currencyCode,
                            onSelect: () =>
                                expenseProvider.setCurrency('GBP', '£'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                // 3. Demo Data Management
                _buildSectionHeader('DATA MANAGEMENT', isDark),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.all(16),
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
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Reset Demo Transactions',
                              style: TextStyle(
                                  fontSize: 14, fontWeight: FontWeight.w600),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Restore initial test records for internal exam viva presentation.',
                              style: TextStyle(
                                fontSize: 12,
                                color: isDark
                                    ? AppTheme.darkTextSecondary
                                    : AppTheme.lightTextSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.warningAmber,
                          foregroundColor: Colors.white,
                        ),
                        onPressed: () =>
                            _confirmResetData(context, expenseProvider),
                        icon: const Icon(Icons.restore_rounded, size: 18),
                        label: const Text('Reset'),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                // 4. College Exam & App Info Card
                _buildSectionHeader(
                    'COLLEGE EXAMINATION & PROJECT DETAILS', isDark),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: isDark
                        ? const Color(0xFF131D2E)
                        : const Color(0xFFF1F5F9),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color:
                          isDark ? AppTheme.darkBorder : AppTheme.lightBorder,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: AppTheme.primaryGreen.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Icon(
                              Icons.school_rounded,
                              color: AppTheme.primaryGreen,
                              size: 22,
                            ),
                          ),
                          const SizedBox(width: 12),
                          const Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'SRKR Engineering College (Autonomous)',
                                  style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold),
                                ),
                                Text(
                                  'Tinkering Lab - UI Design Using Flutter | Course Code: B23CS3112',
                                  style: TextStyle(
                                      fontSize: 12, color: Color(0xFF64748B)),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      const Divider(),
                      const SizedBox(height: 12),
                      _buildDetailRow(
                          'Project Name', 'ExpenseEase Web Mini-Project'),
                      _buildDetailRow(
                          'Architecture', 'Provider (ChangeNotifier) Pattern'),
                      _buildDetailRow('API Service',
                          'Frankfurter Currency REST API (ECB V2)'),
                      _buildDetailRow(
                          'Charts Engine', 'fl_chart (Interactive Pie Chart)'),
                      _buildDetailRow('Storage Driver',
                          'Browser LocalStorage + In-Memory Fallback'),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title, bool isDark) {
    return Text(
      title,
      style: TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.w700,
        color:
            isDark ? AppTheme.darkTextSecondary : AppTheme.lightTextSecondary,
        letterSpacing: 1.1,
      ),
    );
  }

  Widget _buildCurrencyChip({
    required String label,
    required String code,
    required String symbol,
    required String selectedCode,
    required VoidCallback onSelect,
  }) {
    final isSelected = selectedCode == code;
    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (_) => onSelect(),
      selectedColor: AppTheme.primaryGreen.withValues(alpha: 0.2),
      labelStyle: TextStyle(
        fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
        color: isSelected ? AppTheme.primaryGreen : null,
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label,
              style: const TextStyle(fontSize: 12, color: Color(0xFF64748B))),
          Text(value,
              style:
                  const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }

  Future<void> _confirmResetData(
      BuildContext context, ExpenseProvider provider) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Reset Demo Data?'),
        content: const Text(
          'This will restore all default sample transactions and reset search filters. This is ideal for testing before examiner evaluation.',
        ),
        actions: [
          OutlinedButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.warningAmber,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Confirm Reset'),
          ),
        ],
      ),
    );

    if (confirm == true && context.mounted) {
      await provider.resetToDemoData();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Demo transactions restored successfully!'),
          backgroundColor: AppTheme.primaryGreenDark,
        ),
      );
    }
  }
}
