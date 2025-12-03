import 'package:finance_copilot/domain/entities/transaction.dart';

class TransactionModel extends Transaction {
  const TransactionModel({
    required super.id,
    required super.userId,
    required super.date,
    required super.merchant,
    super.description,
    required super.amount,
    required super.category,
    super.isRecurring,
    super.isIncome,
    super.metadata,
  });

  factory TransactionModel.fromJson(Map<String, dynamic> json) {
    return TransactionModel(
      id: json['id'] as String? ?? '',
      userId: json['user_id'] as String? ?? '',
      date: DateTime.parse(json['date'] as String),
      merchant: json['merchant'] as String? ?? '',
      description: json['description'] as String?,
      amount: (json['amount'] as num).toDouble(),
      category: json['category'] as String? ?? 'misc',
      isRecurring: json['is_recurring'] as bool? ?? false,
      isIncome: json['is_income'] as bool? ?? false,
      metadata: (json['extra_metadata'] as Map<String, dynamic>?) ?? {},
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'date': date.toIso8601String().split('T')[0],
      'merchant': merchant,
      'description': description,
      'amount': amount,
      'category': category,
      'is_recurring': isRecurring,
      'is_income': isIncome,
      'extra_metadata': metadata,
    };
  }

  factory TransactionModel.fromEntity(Transaction transaction) {
    return TransactionModel(
      id: transaction.id,
      userId: transaction.userId,
      date: transaction.date,
      merchant: transaction.merchant,
      description: transaction.description,
      amount: transaction.amount,
      category: transaction.category,
      isRecurring: transaction.isRecurring,
      isIncome: transaction.isIncome,
      metadata: transaction.metadata,
    );
  }
}

