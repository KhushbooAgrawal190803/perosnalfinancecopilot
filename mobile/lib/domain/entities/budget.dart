import 'package:equatable/equatable.dart';

class Budget extends Equatable {
  final String id;
  final String userId;
  final String category;
  final double limit;
  final double currentSpend;
  final String month; // YYYY-MM format

  const Budget({
    required this.id,
    required this.userId,
    required this.category,
    required this.limit,
    required this.currentSpend,
    required this.month,
  });

  double get remaining => limit - currentSpend;
  double get percentage => limit > 0 ? (currentSpend / limit * 100).clamp(0, 100) : 0;
  bool get isOver => currentSpend > limit;

  @override
  List<Object?> get props => [id, userId, category, limit, currentSpend, month];
}

