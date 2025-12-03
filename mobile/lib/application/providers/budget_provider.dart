import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:finance_copilot/data/remote/api_client.dart';
import 'package:finance_copilot/data/models/budget_model.dart';
import 'package:finance_copilot/application/providers/auth_provider.dart';

final budgetProvider = StateNotifierProvider<BudgetNotifier, BudgetState>((ref) {
  return BudgetNotifier(ref.read(apiClientProvider));
});

class BudgetState {
  final List<BudgetModel> budgets;
  final Map<String, dynamic>? progress;
  final bool isLoading;
  final String? error;

  BudgetState({
    this.budgets = const [],
    this.progress,
    this.isLoading = false,
    this.error,
  });

  BudgetState copyWith({
    List<BudgetModel>? budgets,
    Map<String, dynamic>? progress,
    bool? isLoading,
    String? error,
  }) {
    return BudgetState(
      budgets: budgets ?? this.budgets,
      progress: progress ?? this.progress,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

class BudgetNotifier extends StateNotifier<BudgetState> {
  final ApiClient _apiClient;

  BudgetNotifier(this._apiClient) : super(BudgetState()) {
    loadBudgets();
  }

  Future<void> loadBudgets({String? month}) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final budgets = await _apiClient.getBudgets(month);
      state = state.copyWith(
        budgets: budgets,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  Future<void> loadProgress(String month) async {
    try {
      final progress = await _apiClient.getBudgetProgress(month);
      state = state.copyWith(progress: progress);
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }

  Future<bool> createBudget({
    required String category,
    required double limit,
    required String month,
  }) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final budget = await _apiClient.createBudget({
        'category': category,
        'limit': limit,
        'month': month,
      });

      state = state.copyWith(
        budgets: [...state.budgets, budget],
        isLoading: false,
      );
      return true;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
      return false;
    }
  }

  void clearError() {
    state = state.copyWith(error: null);
  }
}

