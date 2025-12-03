import 'package:json_annotation/json_annotation.dart';
import 'package:finance_copilot/domain/entities/transaction.dart';

part 'transaction_model.g.dart';

@JsonSerializable()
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

  factory TransactionModel.fromJson(Map<String, dynamic> json) =>
      _$TransactionModelFromJson(json);

  Map<String, dynamic> toJson() => _$TransactionModelToJson(this);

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

