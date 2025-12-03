import 'package:equatable/equatable.dart';

class Transaction extends Equatable {
  final String id;
  final String userId;
  final DateTime date;
  final String merchant;
  final String? description;
  final double amount;
  final String category;
  final bool isRecurring;
  final bool isIncome;
  final Map<String, dynamic> metadata;

  const Transaction({
    required this.id,
    required this.userId,
    required this.date,
    required this.merchant,
    this.description,
    required this.amount,
    required this.category,
    this.isRecurring = false,
    this.isIncome = false,
    this.metadata = const {},
  });

  @override
  List<Object?> get props => [
        id,
        userId,
        date,
        merchant,
        description,
        amount,
        category,
        isRecurring,
        isIncome,
        metadata,
      ];
}

