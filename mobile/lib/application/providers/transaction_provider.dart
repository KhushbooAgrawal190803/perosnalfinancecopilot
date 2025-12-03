import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:finance_copilot/data/remote/api_client.dart';
import 'package:finance_copilot/data/models/transaction_model.dart';

final transactionProvider = StateNotifierProvider<TransactionNotifier, TransactionState>((ref) {
  return TransactionNotifier(ref.read(apiClientProvider));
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

  TransactionNotifier(this._apiClient) : super(TransactionState()) {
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

  void clearError() {
    state = state.copyWith(error: null);
  }
}

