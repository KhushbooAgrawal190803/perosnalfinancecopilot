import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:finance_copilot/presentation/theme/app_theme.dart';
import 'package:finance_copilot/presentation/widgets/charts/donut_chart.dart';
import 'package:finance_copilot/presentation/widgets/charts/line_chart.dart';
import 'package:finance_copilot/application/providers/transaction_provider.dart';
import 'package:finance_copilot/application/providers/currency_provider.dart';

class DashboardScreen extends ConsumerStatefulWidget {
  const DashboardScreen({super.key});

  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundDark,
      appBar: AppBar(
        title: const Text('Dashboard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_outlined),
            onPressed: () {},
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          // Refresh data
          ref.read(transactionProvider.notifier).loadTransactions(refresh: true);
        },
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Quick Stats
              _buildQuickStats(),
              const SizedBox(height: 24),
              
              // AI Insight Card
              _buildAIInsightCard(),
              const SizedBox(height: 24),
              
              // Monthly Spending
              Text(
                'Monthly Spending',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: AppTheme.textPrimary,
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                height: 200,
                child: Consumer(
                  builder: (context, ref, child) {
                    final currency = ref.watch(currencyProvider).currentCurrency;
                    return LineChartWidget(
                      data: _getMonthlySpendingData(),
                      currencySymbol: currency.symbol,
                    );
                  },
                ),
              ),
              const SizedBox(height: 24),
              
              // Category Breakdown
              Text(
                'Category Breakdown',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: AppTheme.textPrimary,
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 16),
              DonutChartWidget(
                data: _getCategoryBreakdownData(),
              ),
              const SizedBox(height: 24),
              
              // Recent Transactions
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Recent Transactions',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          color: AppTheme.textPrimary,
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  TextButton(
                    onPressed: () {
                      Navigator.of(context).pushNamed('/transactions');
                    },
                    child: const Text('View All'),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              _buildRecentTransactions(),
            ],
          ),
        ),
      ),
      bottomNavigationBar: _buildBottomNavBar(context),
    );
  }

  Widget _buildQuickStats() {
    final transactionState = ref.watch(transactionProvider);
    final transactions = transactionState.transactions;
    final currencyNotifier = ref.watch(currencyProvider.notifier);
    
    // Calculate current month's income and expenses
    final now = DateTime.now();
    
    double totalIncome = 0;
    double totalSpend = 0;
    
    for (var tx in transactions) {
      if (tx.date.year == now.year && tx.date.month == now.month) {
        if (tx.isIncome) {
          totalIncome += tx.amount;
        } else {
          totalSpend += tx.amount;
        }
      }
    }
    
    return Row(
      children: [
        Expanded(
          child: _buildStatCard(
            'Total Income',
            currencyNotifier.formatAmount(totalIncome),
            Icons.trending_up,
            AppTheme.success,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildStatCard(
            'Total Spend',
            currencyNotifier.formatAmount(totalSpend),
            Icons.trending_down,
            AppTheme.error,
          ),
        ),
      ],
    );
  }

  Widget _buildStatCard(String label, String value, IconData icon, Color color) {
    return Card(
      elevation: 0,
      color: AppTheme.cardColor,
      child: Container(
        padding: const EdgeInsets.all(20.0),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: AppTheme.divider,
            width: 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: color.withOpacity(0.15),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: color, size: 22),
            ),
            const SizedBox(height: 16),
            Text(
              label,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppTheme.textSecondary,
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
            ),
            const SizedBox(height: 6),
            Text(
              value,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    color: AppTheme.textPrimary,
                    fontWeight: FontWeight.w700,
                    fontSize: 24,
                  ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAIInsightCard() {
    return Card(
      elevation: 0,
      color: AppTheme.cardElevated,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: AppTheme.accent.withOpacity(0.2),
            width: 1,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppTheme.accent.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(
                      Icons.insights,
                      color: AppTheme.accent,
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    'Insight',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: AppTheme.textPrimary,
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Consumer(
                builder: (context, ref, child) {
                  final transactionState = ref.watch(transactionProvider);
                  final transactions = transactionState.transactions;
                  
                  // Generate simple insight based on actual data
                  String insightText;
                  if (transactions.isEmpty) {
                    insightText = 'Add transactions to see AI-powered insights about your spending patterns.';
                  } else {
                    final now = DateTime.now();
                    final thisMonthSpending = transactions
                        .where((tx) => !tx.isIncome && tx.date.year == now.year && tx.date.month == now.month)
                        .fold(0.0, (sum, tx) => sum + tx.amount);
                    
                    if (thisMonthSpending > 0) {
                      insightText = 'You\'ve spent ${ref.watch(currencyProvider.notifier).formatAmount(thisMonthSpending)} this month. Track your progress in the Insights tab.';
                    } else {
                      insightText = 'Start tracking your expenses to get personalized insights.';
                    }
                  }
                  
                  return Text(
                    insightText,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: AppTheme.textSecondary,
                          height: 1.5,
                          fontSize: 14,
                        ),
                  );
                },
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () {
                    Navigator.of(context).pushNamed('/insights');
                  },
                  icon: const Icon(Icons.arrow_forward, size: 18),
                  label: const Text('View Insights'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppTheme.accent,
                    side: const BorderSide(color: AppTheme.accent, width: 1.5),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRecentTransactions() {
    final transactionState = ref.watch(transactionProvider);
    final currencyNotifier = ref.watch(currencyProvider.notifier);
    final recentTransactions = transactionState.transactions.take(5).toList();

    if (recentTransactions.isEmpty) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            children: [
              Icon(
                Icons.receipt_long_outlined,
                size: 48,
                color: AppTheme.textSecondary.withOpacity(0.5),
              ),
              const SizedBox(height: 12),
              const Text(
                'No transactions yet',
                style: TextStyle(
                  color: AppTheme.textSecondary,
                  fontSize: 16,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Add your first transaction to get started',
                style: TextStyle(
                  color: AppTheme.textSecondary,
                  fontSize: 12,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      );
    }

    return Column(
      children: recentTransactions.map((tx) {
        final isIncome = tx.isIncome;
        final amountColor = isIncome ? AppTheme.success : AppTheme.error;
        final displayAmount = currencyNotifier.formatAmount(tx.amount);
        
        // Calculate relative date
        final now = DateTime.now();
        final difference = now.difference(tx.date).inDays;
        String dateText;
        if (difference == 0) {
          dateText = 'Today';
        } else if (difference == 1) {
          dateText = 'Yesterday';
        } else if (difference < 7) {
          dateText = '$difference days ago';
        } else {
          dateText = '${tx.date.day}/${tx.date.month}/${tx.date.year}';
        }

        return Card(
          margin: const EdgeInsets.only(bottom: 8),
          child: ListTile(
            leading: Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: AppTheme.accent.withOpacity(0.15),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                _getCategoryIcon(tx.category),
                color: AppTheme.accent,
                size: 22,
              ),
            ),
            title: Text(
              tx.merchant,
              style: const TextStyle(color: AppTheme.textPrimary),
            ),
            subtitle: Text(
              dateText,
              style: const TextStyle(color: AppTheme.textSecondary),
            ),
            trailing: Text(
              displayAmount,
              style: TextStyle(
                color: amountColor,
                fontWeight: FontWeight.bold,
              ),
            ),
            onTap: () {
              Navigator.of(context).pushNamed('/transactions');
            },
          ),
        );
      }).toList(),
    );
  }

  IconData _getCategoryIcon(String category) {
    switch (category.toLowerCase()) {
      case 'food':
        return Icons.restaurant;
      case 'groceries':
        return Icons.shopping_cart;
      case 'shopping':
        return Icons.shopping_bag;
      case 'transport':
        return Icons.directions_car;
      case 'subscriptions':
        return Icons.subscriptions;
      case 'entertainment':
        return Icons.movie;
      case 'utilities':
        return Icons.lightbulb_outline;
      case 'rent':
        return Icons.home;
      case 'healthcare':
        return Icons.local_hospital;
      default:
        return Icons.category;
    }
  }

  Widget _buildBottomNavBar(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.cardColor,
        border: Border(
          top: BorderSide(
            color: AppTheme.divider,
            width: 1,
          ),
        ),
      ),
      child: BottomNavigationBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        selectedItemColor: AppTheme.accent,
        unselectedItemColor: AppTheme.textSecondary,
        selectedLabelStyle: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
        unselectedLabelStyle: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w500,
        ),
        currentIndex: 0,
      type: BottomNavigationBarType.fixed,
      onTap: (index) {
        switch (index) {
          case 0:
            // Already on dashboard
            break;
          case 1:
            Navigator.of(context).pushReplacementNamed('/transactions');
            break;
          case 2:
            Navigator.of(context).pushReplacementNamed('/budgets');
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
      ),
    );
  }

  List<Map<String, dynamic>> _getMonthlySpendingData() {
    final transactionState = ref.watch(transactionProvider);
    final transactions = transactionState.transactions;
    
    // Get last 30 days of spending
    final now = DateTime.now();
    final dailySpending = <DateTime, double>{};
    
    for (var i = 29; i >= 0; i--) {
      final date = DateTime(now.year, now.month, now.day - i);
      dailySpending[date] = 0.0;
    }
    
    for (var tx in transactions) {
      if (!tx.isIncome) {
        final txDate = DateTime(tx.date.year, tx.date.month, tx.date.day);
        if (dailySpending.containsKey(txDate)) {
          dailySpending[txDate] = dailySpending[txDate]! + tx.amount;
        }
      }
    }
    
    return dailySpending.entries.map((e) {
      return {
        'date': e.key,
        'amount': e.value,
      };
    }).toList();
  }

  List<Map<String, dynamic>> _getCategoryBreakdownData() {
    final transactionState = ref.watch(transactionProvider);
    final transactions = transactionState.transactions;
    
    // Calculate category totals for current month
    final now = DateTime.now();
    final categoryTotals = <String, double>{};
    
    for (var tx in transactions) {
      if (!tx.isIncome && tx.date.year == now.year && tx.date.month == now.month) {
        categoryTotals[tx.category] = (categoryTotals[tx.category] ?? 0) + tx.amount;
      }
    }
    
    // Define colors for categories
    final categoryColors = {
      'food': AppTheme.error,
      'transport': AppTheme.accent,
      'shopping': AppTheme.accentSecondary,
      'subscriptions': AppTheme.success,
      'groceries': const Color(0xFF9C27B0),
      'entertainment': const Color(0xFF2196F3),
      'utilities': const Color(0xFF009688),
      'rent': const Color(0xFFFF5722),
      'healthcare': const Color(0xFF4CAF50),
      'misc': AppTheme.textSecondary,
    };
    
    return categoryTotals.entries.map((e) {
      return {
        'category': e.key.toUpperCase(),
        'amount': e.value,
        'color': categoryColors[e.key.toLowerCase()] ?? AppTheme.textSecondary,
      };
    }).toList();
  }
}

