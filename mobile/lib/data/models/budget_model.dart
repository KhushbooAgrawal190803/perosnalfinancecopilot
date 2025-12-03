import 'package:json_annotation/json_annotation.dart';
import 'package:finance_copilot/domain/entities/budget.dart';

part 'budget_model.g.dart';

@JsonSerializable()
class BudgetModel extends Budget {
  const BudgetModel({
    required super.id,
    required super.userId,
    required super.category,
    required super.limit,
    required super.currentSpend,
    required super.month,
  });

  factory BudgetModel.fromJson(Map<String, dynamic> json) =>
      _$BudgetModelFromJson(json);

  Map<String, dynamic> toJson() => _$BudgetModelToJson(this);

  factory BudgetModel.fromEntity(Budget budget) {
    return BudgetModel(
      id: budget.id,
      userId: budget.userId,
      category: budget.category,
      limit: budget.limit,
      currentSpend: budget.currentSpend,
      month: budget.month,
    );
  }
}

