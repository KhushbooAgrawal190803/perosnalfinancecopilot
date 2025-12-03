import 'dart:io';
import 'package:dio/dio.dart';
import 'package:finance_copilot/data/models/transaction_model.dart';
import 'package:finance_copilot/data/models/budget_model.dart';
import 'package:finance_copilot/data/models/user_model.dart';

class ApiClient {
  final Dio _dio;

  ApiClient(this._dio);

  // Auth
  Future<UserModel> signup(Map<String, dynamic> data) async {
    final response = await _dio.post('/v1/auth/signup', data: data);
    return UserModel.fromJson(response.data);
  }

  Future<Map<String, dynamic>> login(String email, String password) async {
    final response = await _dio.post(
      '/v1/auth/login',
      data: {'email': email, 'password': password},
      options: Options(contentType: 'application/x-www-form-urlencoded'),
    );
    return response.data as Map<String, dynamic>;
  }

  Future<UserModel> getCurrentUser() async {
    final response = await _dio.get('/v1/auth/me');
    return UserModel.fromJson(response.data);
  }

  // Upload
  Future<Map<String, dynamic>> uploadPdf(File file) async {
    final formData = FormData.fromMap({
      'file': await MultipartFile.fromFile(file.path, filename: file.path.split('/').last),
    });
    final response = await _dio.post('/v1/upload/pdf', data: formData);
    return response.data as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> uploadImage(File file) async {
    final formData = FormData.fromMap({
      'file': await MultipartFile.fromFile(file.path, filename: file.path.split('/').last),
    });
    final response = await _dio.post('/v1/upload/image', data: formData);
    return response.data as Map<String, dynamic>;
  }

  // Transactions
  Future<TransactionModel> createTransaction(Map<String, dynamic> data) async {
    final response = await _dio.post('/v1/transactions', data: data);
    return TransactionModel.fromJson(response.data);
  }

  Future<List<TransactionModel>> importTransactions(Map<String, dynamic> data) async {
    final response = await _dio.post('/v1/transactions/import', data: data);
    return (response.data as List).map((e) => TransactionModel.fromJson(e)).toList();
  }

  Future<List<TransactionModel>> getTransactions({
    int? limit,
    int? offset,
    String? month,
    String? category,
  }) async {
    final response = await _dio.get(
      '/v1/transactions',
      queryParameters: {
        if (limit != null) 'limit': limit,
        if (offset != null) 'offset': offset,
        if (month != null) 'month': month,
        if (category != null) 'category': category,
      },
    );
    return (response.data as List).map((e) => TransactionModel.fromJson(e)).toList();
  }

  Future<Map<String, dynamic>> updateTransactionCategory(
    String id,
    Map<String, dynamic> data,
  ) async {
    final response = await _dio.patch('/v1/transactions/$id/category', data: data);
    return response.data as Map<String, dynamic>;
  }

  Future<TransactionModel> updateTransaction(String id, Map<String, dynamic> data) async {
    final response = await _dio.put('/v1/transactions/$id', data: data);
    return TransactionModel.fromJson(response.data);
  }

  Future<void> deleteTransaction(String id) async {
    await _dio.delete('/v1/transactions/$id');
  }

  // AI
  Future<Map<String, dynamic>> queryAI(Map<String, dynamic> data) async {
    final response = await _dio.post('/v1/ai/query', data: data);
    return response.data as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> getInsights(String month) async {
    final response = await _dio.post(
      '/v1/ai/insights',
      queryParameters: {'month': month},
    );
    return response.data as Map<String, dynamic>;
  }

  // Budgets
  Future<BudgetModel> createBudget(Map<String, dynamic> data) async {
    final response = await _dio.post('/v1/budgets', data: data);
    return BudgetModel.fromJson(response.data);
  }

  Future<List<BudgetModel>> getBudgets(String? month) async {
    final response = await _dio.get(
      '/v1/budgets',
      queryParameters: {if (month != null) 'month': month},
    );
    return (response.data as List).map((e) => BudgetModel.fromJson(e)).toList();
  }

  Future<Map<String, dynamic>> getBudgetProgress(String month) async {
    final response = await _dio.get(
      '/v1/budgets/progress',
      queryParameters: {'month': month},
    );
    return response.data as Map<String, dynamic>;
  }
}
