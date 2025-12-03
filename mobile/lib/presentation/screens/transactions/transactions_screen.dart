import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:finance_copilot/presentation/theme/app_theme.dart';
import 'package:finance_copilot/application/providers/transaction_provider.dart';
import 'package:finance_copilot/application/providers/currency_provider.dart';
import 'package:finance_copilot/presentation/widgets/upload_dialog.dart';
import 'package:intl/intl.dart';

class TransactionsScreen extends ConsumerStatefulWidget {
  const TransactionsScreen({super.key});

  @override
  ConsumerState<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends ConsumerState<TransactionsScreen> {
  String _selectedFilter = 'All';
  final List<String> _filters = ['All', 'Food', 'Transport', 'Shopping', 'Subscriptions'];
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >= _scrollController.position.maxScrollExtent * 0.9) {
      // Load more transactions
      ref.read(transactionProvider.notifier).loadTransactions();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundDark,
      appBar: AppBar(
        title: const Text('Transactions'),
        actions: [
          IconButton(
            icon: const Icon(Icons.upload_file),
            onPressed: () {
              _showUploadDialog();
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Filter chips
          SizedBox(
            height: 50,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              itemCount: _filters.length,
              itemBuilder: (context, index) {
                final filter = _filters[index];
                final isSelected = _selectedFilter == filter;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    label: Text(filter),
                    selected: isSelected,
                    onSelected: (selected) {
                      setState(() {
                        _selectedFilter = filter;
                      });
                    },
                    selectedColor: AppTheme.accent,
                    labelStyle: TextStyle(
                      color: isSelected ? AppTheme.backgroundDark : AppTheme.textPrimary,
                    ),
                  ),
                );
              },
            ),
          ),
          // Transactions list
          Expanded(
            child: Consumer(
              builder: (context, ref, child) {
                final transactionState = ref.watch(transactionProvider);
                
                if (transactionState.isLoading && transactionState.transactions.isEmpty) {
                  return const Center(child: CircularProgressIndicator());
                }
                
                if (transactionState.error != null && transactionState.transactions.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          transactionState.error!,
                          style: const TextStyle(color: AppTheme.error),
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: () {
                            ref.read(transactionProvider.notifier).loadTransactions(refresh: true);
                          },
                          child: const Text('Retry'),
                        ),
                      ],
                    ),
                  );
                }
                
                if (transactionState.transactions.isEmpty) {
                  return const Center(
                    child: Text(
                      'No transactions found',
                      style: TextStyle(color: AppTheme.textSecondary),
                    ),
                  );
                }
                
                return RefreshIndicator(
                  onRefresh: () async {
                    await ref.read(transactionProvider.notifier).loadTransactions(refresh: true);
                  },
                  child: ListView.builder(
                    controller: _scrollController,
                    padding: const EdgeInsets.all(16),
                    itemCount: transactionState.transactions.length + (transactionState.hasMore ? 1 : 0),
                    itemBuilder: (context, index) {
                      if (index >= transactionState.transactions.length) {
                        return const Center(
                          child: Padding(
                            padding: EdgeInsets.all(16.0),
                            child: CircularProgressIndicator(),
                          ),
                        );
                      }
                      
                      final tx = transactionState.transactions[index];
                      final currencyNotifier = ref.watch(currencyProvider.notifier);
                      return _buildTransactionCard(
                        merchant: tx.merchant,
                        amount: tx.isIncome ? tx.amount : -tx.amount,
                        category: tx.category,
                        date: tx.date,
                        transactionId: tx.id,
                        formattedAmount: currencyNotifier.formatAmount(tx.amount),
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          _showAddTransactionDialog();
        },
        backgroundColor: AppTheme.accent,
        child: const Icon(Icons.add, color: AppTheme.backgroundDark),
      ),
      bottomNavigationBar: _buildBottomNavBar(context),
    );
  }

  Widget _buildTransactionCard({
    required String merchant,
    required double amount,
    required String category,
    required DateTime date,
    String? transactionId,
    required String formattedAmount,
  }) {
    final isIncome = amount > 0;
    final amountColor = isIncome ? AppTheme.success : AppTheme.error;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: AppTheme.accent.withOpacity(0.2),
          child: Icon(
            _getCategoryIcon(category),
            color: AppTheme.accent,
          ),
        ),
        title: Text(
          merchant,
          style: const TextStyle(
            color: AppTheme.textPrimary,
            fontWeight: FontWeight.w600,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text(
              DateFormat('MMM dd, yyyy').format(date),
              style: const TextStyle(color: AppTheme.textSecondary),
            ),
            const SizedBox(height: 4),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: AppTheme.cardColor,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                category.toUpperCase(),
                style: const TextStyle(
                  color: AppTheme.textSecondary,
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              formattedAmount,
              style: TextStyle(
                color: amountColor,
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
            if (isIncome)
              const Text(
                'Income',
                style: TextStyle(
                  color: AppTheme.success,
                  fontSize: 10,
                ),
              ),
          ],
        ),
        onTap: () {
          _showTransactionDetails(merchant, amount, category, date, transactionId);
        },
      ),
    );
  }

  IconData _getCategoryIcon(String category) {
    switch (category.toLowerCase()) {
      case 'food':
        return Icons.restaurant;
      case 'transport':
        return Icons.directions_car;
      case 'shopping':
        return Icons.shopping_bag;
      case 'subscriptions':
        return Icons.subscriptions;
      case 'groceries':
        return Icons.shopping_cart;
      case 'entertainment':
        return Icons.movie;
      default:
        return Icons.category;
    }
  }

  void _showUploadDialog() {
    showDialog(
      context: context,
      builder: (context) => const UploadDialog(),
    );
  }

  void _showAddTransactionDialog() {
    final merchantController = TextEditingController();
    final amountController = TextEditingController();
    final descriptionController = TextEditingController();
    String selectedCategory = 'food';
    bool isIncome = false;
    DateTime selectedDate = DateTime.now();

    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              backgroundColor: AppTheme.cardColor,
              title: const Text(
                'Add Transaction',
                style: TextStyle(color: AppTheme.textPrimary),
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Merchant Name
                    TextField(
                      controller: merchantController,
                      style: const TextStyle(color: AppTheme.textPrimary),
                      decoration: const InputDecoration(
                        labelText: 'Merchant/Description',
                        labelStyle: TextStyle(color: AppTheme.textSecondary),
                        enabledBorder: UnderlineInputBorder(
                          borderSide: BorderSide(color: AppTheme.textSecondary),
                        ),
                        focusedBorder: UnderlineInputBorder(
                          borderSide: BorderSide(color: AppTheme.accent),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    // Amount
                    Consumer(
                      builder: (context, ref, child) {
                        final currency = ref.watch(currencyProvider).currentCurrency;
                        return TextField(
                          controller: amountController,
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          style: const TextStyle(color: AppTheme.textPrimary),
                          decoration: InputDecoration(
                            labelText: 'Amount (${currency.code})',
                            labelStyle: const TextStyle(color: AppTheme.textSecondary),
                            prefixText: '${currency.symbol} ',
                            prefixStyle: const TextStyle(color: AppTheme.textPrimary),
                            helperText: 'Enter amount in ${currency.name}',
                            helperStyle: const TextStyle(
                              color: AppTheme.textSecondary,
                              fontSize: 11,
                            ),
                            enabledBorder: const UnderlineInputBorder(
                              borderSide: BorderSide(color: AppTheme.textSecondary),
                            ),
                            focusedBorder: const UnderlineInputBorder(
                              borderSide: BorderSide(color: AppTheme.accent),
                            ),
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 16),
                    // Category Dropdown
                    DropdownButtonFormField<String>(
                      value: selectedCategory,
                      dropdownColor: AppTheme.cardColor,
                      style: const TextStyle(color: AppTheme.textPrimary),
                      decoration: const InputDecoration(
                        labelText: 'Category',
                        labelStyle: TextStyle(color: AppTheme.textSecondary),
                        enabledBorder: UnderlineInputBorder(
                          borderSide: BorderSide(color: AppTheme.textSecondary),
                        ),
                        focusedBorder: UnderlineInputBorder(
                          borderSide: BorderSide(color: AppTheme.accent),
                        ),
                      ),
                      items: const [
                        DropdownMenuItem(value: 'food', child: Text('Food')),
                        DropdownMenuItem(value: 'groceries', child: Text('Groceries')),
                        DropdownMenuItem(value: 'rent', child: Text('Rent')),
                        DropdownMenuItem(value: 'transport', child: Text('Transport')),
                        DropdownMenuItem(value: 'shopping', child: Text('Shopping')),
                        DropdownMenuItem(value: 'subscriptions', child: Text('Subscriptions')),
                        DropdownMenuItem(value: 'entertainment', child: Text('Entertainment')),
                        DropdownMenuItem(value: 'utilities', child: Text('Utilities')),
                        DropdownMenuItem(value: 'healthcare', child: Text('Healthcare')),
                        DropdownMenuItem(value: 'misc', child: Text('Miscellaneous')),
                      ],
                      onChanged: (value) {
                        setState(() {
                          selectedCategory = value!;
                        });
                      },
                    ),
                    const SizedBox(height: 16),
                    // Date Picker
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text(
                        'Date',
                        style: TextStyle(color: AppTheme.textSecondary, fontSize: 12),
                      ),
                      subtitle: Text(
                        DateFormat('MMM dd, yyyy').format(selectedDate),
                        style: const TextStyle(color: AppTheme.textPrimary, fontSize: 16),
                      ),
                      trailing: const Icon(Icons.calendar_today, color: AppTheme.accent),
                      onTap: () async {
                        final picked = await showDatePicker(
                          context: context,
                          initialDate: selectedDate,
                          firstDate: DateTime(2020),
                          lastDate: DateTime.now(),
                          builder: (context, child) {
                            return Theme(
                              data: ThemeData.dark().copyWith(
                                colorScheme: const ColorScheme.dark(
                                  primary: AppTheme.accent,
                                  surface: AppTheme.cardColor,
                                ),
                              ),
                              child: child!,
                            );
                          },
                        );
                        if (picked != null) {
                          setState(() {
                            selectedDate = picked;
                          });
                        }
                      },
                    ),
                    const SizedBox(height: 8),
                    // Income/Expense Toggle
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text(
                        'Is this income?',
                        style: TextStyle(color: AppTheme.textPrimary),
                      ),
                      value: isIncome,
                      activeColor: AppTheme.success,
                      onChanged: (value) {
                        setState(() {
                          isIncome = value;
                        });
                      },
                    ),
                    const SizedBox(height: 8),
                    // Description (Optional)
                    TextField(
                      controller: descriptionController,
                      style: const TextStyle(color: AppTheme.textPrimary),
                      maxLines: 2,
                      decoration: const InputDecoration(
                        labelText: 'Notes (Optional)',
                        labelStyle: TextStyle(color: AppTheme.textSecondary),
                        enabledBorder: UnderlineInputBorder(
                          borderSide: BorderSide(color: AppTheme.textSecondary),
                        ),
                        focusedBorder: UnderlineInputBorder(
                          borderSide: BorderSide(color: AppTheme.accent),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.of(dialogContext).pop();
                  },
                  child: const Text(
                    'Cancel',
                    style: TextStyle(color: AppTheme.textSecondary),
                  ),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.accent,
                  ),
                  onPressed: () {
                    // Validate
                    if (merchantController.text.isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Please enter a merchant name'),
                          backgroundColor: AppTheme.error,
                        ),
                      );
                      return;
                    }
                    
                    final amount = double.tryParse(amountController.text);
                    if (amount == null || amount <= 0) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Please enter a valid amount'),
                          backgroundColor: AppTheme.error,
                        ),
                      );
                      return;
                    }

                    // Convert amount from selected currency to USD for storage
                    final currencyNotifier = ref.read(currencyProvider.notifier);
                    final amountInUSD = currencyNotifier.convertToUSD(amount);
                    
                    // Add transaction
                    ref.read(transactionProvider.notifier).addTransaction(
                      merchant: merchantController.text,
                      amount: amountInUSD,
                      category: selectedCategory,
                      date: selectedDate,
                      isIncome: isIncome,
                      description: descriptionController.text.isEmpty 
                          ? null 
                          : descriptionController.text,
                    );

                    Navigator.of(dialogContext).pop();
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Transaction added successfully'),
                        backgroundColor: AppTheme.success,
                      ),
                    );
                  },
                  child: const Text(
                    'Add',
                    style: TextStyle(color: AppTheme.backgroundDark),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _showTransactionDetails(String merchant, double amount, String category, DateTime date, String? transactionId) {
    Navigator.of(context).pushNamed(
      '/transaction-details',
      arguments: {
        'transactionId': transactionId ?? '',
        'merchant': merchant,
        'amount': amount,
        'category': category,
        'date': date,
        'description': null,
      },
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(color: AppTheme.textSecondary),
          ),
          Text(
            value,
            style: const TextStyle(
              color: AppTheme.textPrimary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomNavBar(BuildContext context) {
    return BottomNavigationBar(
      backgroundColor: AppTheme.cardColor,
      selectedItemColor: AppTheme.accent,
      unselectedItemColor: AppTheme.textSecondary,
      currentIndex: 1,
      type: BottomNavigationBarType.fixed,
      onTap: (index) {
        switch (index) {
          case 0:
            Navigator.of(context).pushReplacementNamed('/dashboard');
            break;
          case 1:
            // Already on transactions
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
    );
  }

  void _showCategoryPicker(String transactionId, String currentCategory) {
    final categories = ['food', 'groceries', 'rent', 'transport', 'shopping', 'subscriptions', 'entertainment', 'misc'];
    
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: AppTheme.cardColor,
          title: const Text('Select Category', style: TextStyle(color: AppTheme.textPrimary)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: categories.map((cat) {
              return ListTile(
                title: Text(cat.toUpperCase()),
                selected: cat == currentCategory,
                onTap: () {
                  ref.read(transactionProvider.notifier).updateCategory(transactionId, cat);
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Category updated to $cat'),
                      backgroundColor: AppTheme.success,
                    ),
                  );
                },
              );
            }).toList(),
          ),
        );
      },
    );
  }
}

