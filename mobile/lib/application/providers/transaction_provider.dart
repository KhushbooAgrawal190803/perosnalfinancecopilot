import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:finance_copilot/data/remote/api_client.dart';
import 'package:finance_copilot/data/models/transaction_model.dart';
import 'package:finance_copilot/application/providers/auth_provider.dart';
import 'package:finance_copilot/application/providers/currency_provider.dart';
import 'package:intl/intl.dart';

final transactionProvider = StateNotifierProvider<TransactionNotifier, TransactionState>((ref) {
  return TransactionNotifier(ref.read(apiClientProvider), ref.read(currencyProvider.notifier));
});

class TransactionState {
  final List<TransactionModel> transactions;
  final bool isLoading;
  final String? error;
  final bool hasMore;
  final int currentOffset;

  TransactionState({
    this.transactions = const [],
    this.isLoading = false,
    this.error,
    this.hasMore = true,
    this.currentOffset = 0,
  });

  TransactionState copyWith({
    List<TransactionModel>? transactions,
    bool? isLoading,
    String? error,
    bool? hasMore,
    int? currentOffset,
  }) {
    return TransactionState(
      transactions: transactions ?? this.transactions,
      isLoading: isLoading ?? this.isLoading,
      error: error,
      hasMore: hasMore ?? this.hasMore,
      currentOffset: currentOffset ?? this.currentOffset,
    );
  }
}

class TransactionNotifier extends StateNotifier<TransactionState> {
  final ApiClient _apiClient;
  final CurrencyNotifier _currencyNotifier;

  TransactionNotifier(this._apiClient, this._currencyNotifier) : super(TransactionState()) {
    loadTransactions();
  }

  Future<void> loadTransactions({
    int limit = 50,
    String? month,
    String? category,
    bool refresh = false,
  }) async {
    if (refresh) {
      state = state.copyWith(
        transactions: [],
        currentOffset: 0,
        hasMore: true,
      );
    }

    if (state.isLoading || (!state.hasMore && !refresh)) return;

    state = state.copyWith(isLoading: true, error: null);

    try {
      final newTransactions = await _apiClient.getTransactions(
        limit: limit,
        offset: state.currentOffset,
        month: month,
        category: category,
      );

      state = state.copyWith(
        transactions: refresh
            ? newTransactions
            : [...state.transactions, ...newTransactions],
        isLoading: false,
        hasMore: newTransactions.length == limit,
        currentOffset: state.currentOffset + newTransactions.length,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  Future<void> importTransactions(String rawText) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final imported = await _apiClient.importTransactions({
        'raw_text': rawText,
      });

      state = state.copyWith(
        transactions: [...imported, ...state.transactions],
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  Future<void> addTransaction({
    required String merchant,
    required double amount,
    required String category,
    required DateTime date,
    required bool isIncome,
    String? description,
  }) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final newTransaction = await _apiClient.createTransaction({
        'merchant': merchant,
        'amount': amount,
        'category': category,
        'date': date.toIso8601String().split('T')[0], // YYYY-MM-DD format
        'is_income': isIncome,
        'description': description,
      });

      state = state.copyWith(
        transactions: [newTransaction, ...state.transactions],
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
      rethrow;
    }
  }

  Future<void> updateCategory(String transactionId, String category) async {
    try {
      await _apiClient.updateTransactionCategory(transactionId, {
        'category': category,
      });

      state = state.copyWith(
        transactions: state.transactions.map((tx) {
          if (tx.id == transactionId) {
            return TransactionModel(
              id: tx.id,
              userId: tx.userId,
              date: tx.date,
              merchant: tx.merchant,
              description: tx.description,
              amount: tx.amount,
              category: category,
              isRecurring: tx.isRecurring,
              isIncome: tx.isIncome,
              metadata: tx.metadata,
            );
          }
          return tx;
        }).toList(),
      );
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }

  Future<void> updateTransaction({
    required String transactionId,
    required String merchant,
    required double amount,
    required String category,
    required DateTime date,
    bool isIncome = false,
    String? description,
  }) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      // Convert amount to USD before sending to backend
      final amountInUSD = _currencyNotifier.convertToUSD(amount);

      final updatedTransaction = await _apiClient.updateTransaction(transactionId, {
        'merchant': merchant,
        'amount': amountInUSD,
        'category': category,
        'date': DateFormat('yyyy-MM-dd').format(date),
        'is_income': isIncome,
        'description': description,
      });

      state = state.copyWith(
        transactions: state.transactions.map((tx) {
          if (tx.id == transactionId) {
            return updatedTransaction;
          }
          return tx;
        }).toList(),
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  Future<void> deleteTransaction(String transactionId) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      await _apiClient.deleteTransaction(transactionId);

      state = state.copyWith(
        transactions: state.transactions.where((tx) => tx.id != transactionId).toList(),
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  void clearError() {
    state = state.copyWith(error: null);
  }
}

