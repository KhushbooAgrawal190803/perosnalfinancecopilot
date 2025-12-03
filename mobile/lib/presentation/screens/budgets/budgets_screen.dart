import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:finance_copilot/presentation/theme/app_theme.dart';
import 'package:finance_copilot/application/providers/budget_provider.dart';
import 'package:finance_copilot/application/providers/currency_provider.dart';
import 'package:intl/intl.dart';

class BudgetsScreen extends ConsumerStatefulWidget {
  const BudgetsScreen({super.key});

  @override
  ConsumerState<BudgetsScreen> createState() => _BudgetsScreenState();
}

class _BudgetsScreenState extends ConsumerState<BudgetsScreen> {
  @override
  void initState() {
    super.initState();
    final currentMonth = DateFormat('yyyy-MM').format(DateTime.now());
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(budgetProvider.notifier).loadBudgets(month: currentMonth);
      ref.read(budgetProvider.notifier).loadProgress(currentMonth);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundDark,
      appBar: AppBar(
        title: const Text('Budgets'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () {
              _showAddBudgetDialog();
            },
          ),
        ],
      ),
      body: Consumer(
        builder: (context, ref, child) {
          final budgetState = ref.watch(budgetProvider);
          
          if (budgetState.isLoading && budgetState.budgets.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }
          
          if (budgetState.error != null && budgetState.budgets.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    budgetState.error!,
                    style: const TextStyle(color: AppTheme.error),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {
                      final currentMonth = DateFormat('yyyy-MM').format(DateTime.now());
                      ref.read(budgetProvider.notifier).loadBudgets(month: currentMonth);
                    },
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }
          
          if (budgetState.budgets.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text(
                    'No budgets set',
                    style: TextStyle(color: AppTheme.textSecondary),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => _showAddBudgetDialog(),
                    child: const Text('Create Budget'),
                  ),
                ],
              ),
            );
          }
          
          return RefreshIndicator(
            onRefresh: () async {
              final currentMonth = DateFormat('yyyy-MM').format(DateTime.now());
              await ref.read(budgetProvider.notifier).loadBudgets(month: currentMonth);
              await ref.read(budgetProvider.notifier).loadProgress(currentMonth);
            },
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                ...budgetState.budgets.map((budget) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: _buildBudgetCard(
                      category: budget.category,
                      limit: budget.limit,
                      currentSpend: budget.currentSpend,
                      color: _getCategoryColor(budget.category),
                      budgetId: budget.id,
                    ),
                  );
                }).toList(),
              ],
            ),
          );
        },
      ),
      bottomNavigationBar: _buildBottomNavBar(context),
    );
  }

  Color _getCategoryColor(String category) {
    switch (category.toLowerCase()) {
      case 'food':
        return AppTheme.error;
      case 'transport':
        return AppTheme.accent;
      case 'shopping':
        return AppTheme.accentSecondary;
      case 'subscriptions':
        return AppTheme.success;
      default:
        return AppTheme.textSecondary;
    }
  }

  Widget _buildBudgetCard({
    required String category,
    required double limit,
    required double currentSpend,
    required Color color,
    String? budgetId,
  }) {
    final percentage = (currentSpend / limit * 100).clamp(0, 100);
    final isOver = currentSpend > limit;
    final remaining = limit - currentSpend;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  category,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: AppTheme.textPrimary,
                        fontWeight: FontWeight.bold,
                      ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: isOver
                        ? AppTheme.error.withOpacity(0.2)
                        : AppTheme.success.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    isOver ? 'Over Budget' : 'On Track',
                    style: TextStyle(
                      color: isOver ? AppTheme.error : AppTheme.success,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            // Progress bar
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: percentage / 100,
                minHeight: 12,
                backgroundColor: AppTheme.divider,
                valueColor: AlwaysStoppedAnimation<Color>(
                  isOver ? AppTheme.error : color,
                ),
              ),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${percentage.toStringAsFixed(1)}%',
                  style: const TextStyle(
                    color: AppTheme.textSecondary,
                    fontSize: 12,
                  ),
                ),
                Consumer(
                  builder: (context, ref, child) {
                    final currencyNotifier = ref.watch(currencyProvider.notifier);
                    return Text(
                      '${currencyNotifier.formatAmount(currentSpend)} / ${currencyNotifier.formatAmount(limit)}',
                      style: const TextStyle(
                        color: AppTheme.textSecondary,
                        fontSize: 12,
                      ),
                    );
                  },
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Remaining',
                      style: TextStyle(
                        color: AppTheme.textSecondary,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Consumer(
                      builder: (context, ref, child) {
                        final currencyNotifier = ref.watch(currencyProvider.notifier);
                        return Text(
                          currencyNotifier.formatAmount(remaining.abs()),
                          style: TextStyle(
                            color: isOver ? AppTheme.error : AppTheme.success,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        );
                      },
                    ),
                  ],
                ),
                IconButton(
                  icon: const Icon(Icons.edit, color: AppTheme.accent),
                  onPressed: () {
                    _showEditBudgetDialog(category, limit, budgetId ?? '');
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showAddBudgetDialog() {
    final limitController = TextEditingController();
    final categories = ['food', 'groceries', 'rent', 'transport', 'shopping', 'subscriptions', 'entertainment', 'misc'];
    String? selectedCategory;

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              backgroundColor: AppTheme.cardColor,
              title: const Text('Add Budget', style: TextStyle(color: AppTheme.textPrimary)),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  DropdownButtonFormField<String>(
                    decoration: const InputDecoration(labelText: 'Category'),
                    value: selectedCategory,
                    items: categories.map((cat) {
                      return DropdownMenuItem(
                        value: cat,
                        child: Text(cat.toUpperCase()),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() {
                        selectedCategory = value;
                      });
                    },
                  ),
                  const SizedBox(height: 16),
                  Consumer(
                    builder: (context, ref, child) {
                      final currency = ref.watch(currencyProvider).currentCurrency;
                      return TextField(
                        controller: limitController,
                        decoration: InputDecoration(
                          labelText: 'Budget Limit (${currency.code})',
                          prefixText: '${currency.symbol} ',
                          helperText: 'Enter amount in ${currency.name}',
                          helperStyle: const TextStyle(
                            color: AppTheme.textSecondary,
                            fontSize: 11,
                          ),
                        ),
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      );
                    },
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: () async {
                    if (selectedCategory != null && limitController.text.isNotEmpty) {
                      final limit = double.tryParse(limitController.text);
                      if (limit != null && limit > 0) {
                        // Convert from selected currency to USD for storage
                        final currencyNotifier = ref.read(currencyProvider.notifier);
                        final limitInUSD = currencyNotifier.convertToUSD(limit);
                        
                        final currentMonth = DateFormat('yyyy-MM').format(DateTime.now());
                        final success = await ref.read(budgetProvider.notifier).createBudget(
                          category: selectedCategory!,
                          limit: limitInUSD,
                          month: currentMonth,
                        );
                        if (context.mounted) {
                          Navigator.pop(context);
                          if (success) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Budget created successfully!'),
                                backgroundColor: AppTheme.success,
                              ),
                            );
                          }
                        }
                      }
                    }
                  },
                  child: const Text('Add'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _showEditBudgetDialog(String category, double currentLimit, String budgetId) {
    // Convert current limit from USD to selected currency for display
    final currencyNotifier = ref.read(currencyProvider.notifier);
    final currentLimitInSelectedCurrency = currencyNotifier.convertFromUSD(currentLimit);
    final limitController = TextEditingController(text: currentLimitInSelectedCurrency.toStringAsFixed(2));

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: AppTheme.cardColor,
          title: Text('Edit Budget: ${category.toUpperCase()}', style: const TextStyle(color: AppTheme.textPrimary)),
          content: Consumer(
            builder: (context, ref, child) {
              final currency = ref.watch(currencyProvider).currentCurrency;
              return TextField(
                controller: limitController,
                decoration: InputDecoration(
                  labelText: 'Budget Limit (${currency.code})',
                  prefixText: '${currency.symbol} ',
                  helperText: 'Enter amount in ${currency.name}',
                  helperStyle: const TextStyle(
                    color: AppTheme.textSecondary,
                    fontSize: 11,
                  ),
                ),
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
              );
            },
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                final limit = double.tryParse(limitController.text);
                if (limit != null && limit > 0) {
                  // Convert from selected currency to USD for storage
                  final currencyNotifier = ref.read(currencyProvider.notifier);
                  final limitInUSD = currencyNotifier.convertToUSD(limit);
                  
                  final currentMonth = DateFormat('yyyy-MM').format(DateTime.now());
                  final success = await ref.read(budgetProvider.notifier).createBudget(
                    category: category,
                    limit: limitInUSD,
                    month: currentMonth,
                  );
                  if (context.mounted) {
                    Navigator.pop(context);
                    if (success) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Budget updated successfully!'),
                          backgroundColor: AppTheme.success,
                        ),
                      );
                    }
                  }
                }
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );
  }

  Widget _buildBottomNavBar(BuildContext context) {
    return BottomNavigationBar(
      backgroundColor: AppTheme.cardColor,
      selectedItemColor: AppTheme.accent,
      unselectedItemColor: AppTheme.textSecondary,
      currentIndex: 2,
      type: BottomNavigationBarType.fixed,
      onTap: (index) {
        switch (index) {
          case 0:
            Navigator.of(context).pushReplacementNamed('/dashboard');
            break;
          case 1:
            Navigator.of(context).pushReplacementNamed('/transactions');
            break;
          case 2:
            // Already on budgets
            break;
          case 3:
            Navigator.of(context).pushReplacementNamed('/settings');
            break;
        }
      },
      items: const [
        BottomNavigationBarItem(
          icon: Icon(Icons.dashboard),
          label: 'Dashboard',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.receipt_long),
          label: 'Transactions',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.account_balance_wallet),
          label: 'Budgets',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.settings),
          label: 'Settings',
        ),
      ],
    );
  }
}

