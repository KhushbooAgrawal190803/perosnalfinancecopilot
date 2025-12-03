import 'package:finance_copilot/domain/entities/transaction.dart';
import 'package:finance_copilot/data/remote/api_client.dart';
import 'package:finance_copilot/data/models/transaction_model.dart';

abstract class TransactionRepository {
  Future<List<Transaction>> getTransactions({
    int? limit,
    int? offset,
    String? month,
    String? category,
  });

  Future<List<Transaction>> importTransactions(String rawText);

  Future<void> updateCategory(String transactionId, String category);
}

class TransactionRepositoryImpl implements TransactionRepository {
  final ApiClient _apiClient;

  TransactionRepositoryImpl(this._apiClient);

  @override
  Future<List<Transaction>> getTransactions({
    int? limit,
    int? offset,
    String? month,
    String? category,
  }) async {
    final models = await _apiClient.getTransactions(
      limit: limit,
      offset: offset,
      month: month,
      category: category,
    );
    return models;
  }

  @override
  Future<List<Transaction>> importTransactions(String rawText) async {
    final models = await _apiClient.importTransactions({
      'raw_text': rawText,
    });
    return models;
  }

  @override
  Future<void> updateCategory(String transactionId, String category) async {
    await _apiClient.updateTransactionCategory(transactionId, {
      'category': category,
    });
  }
}

