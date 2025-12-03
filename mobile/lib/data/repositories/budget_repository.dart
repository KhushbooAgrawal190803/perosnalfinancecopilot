import 'package:finance_copilot/domain/entities/budget.dart';
import 'package:finance_copilot/data/remote/api_client.dart';
import 'package:finance_copilot/data/models/budget_model.dart';

abstract class BudgetRepository {
  Future<List<Budget>> getBudgets({String? month});

  Future<Budget> createBudget({
    required String category,
    required double limit,
    required String month,
  });

  Future<Map<String, dynamic>> getBudgetProgress(String month);
}

class BudgetRepositoryImpl implements BudgetRepository {
  final ApiClient _apiClient;

  BudgetRepositoryImpl(this._apiClient);

  @override
  Future<List<Budget>> getBudgets({String? month}) async {
    final models = await _apiClient.getBudgets(month: month);
    return models;
  }

  @override
  Future<Budget> createBudget({
    required String category,
    required double limit,
    required String month,
  }) async {
    final model = await _apiClient.createBudget({
      'category': category,
      'limit': limit,
      'month': month,
    });
    return model;
  }

  @override
  Future<Map<String, dynamic>> getBudgetProgress(String month) async {
    return await _apiClient.getBudgetProgress(month: month);
  }
}

