class BudgetModel {
  final String? id;
  final String? categoryId; // UUID from Supabase
  final String month; // e.g., "02" or "February"
  final int year; // e.g., 2026
  final double limitAmount;
  final String? userId;

  BudgetModel({
    this.id,
    this.categoryId,
    required this.month,
    required this.year,
    required this.limitAmount,
    this.userId,
  });

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'category_id': categoryId,
      'month': month,
      'year': year,
      'limit_amount': limitAmount.toInt(),
      'user_id': userId,
    };
  }

  factory BudgetModel.fromMap(Map<String, dynamic> map) {
    return BudgetModel(
      id: map['id']?.toString(),
      categoryId: map['category_id']?.toString(),
      month: map['month']?.toString() ?? '',
      year: map['year'] as int? ?? DateTime.now().year,
      limitAmount: (map['limit_amount'] as num?)?.toDouble() ?? 0.0,
      userId: map['user_id']?.toString(),
    );
  }
}
