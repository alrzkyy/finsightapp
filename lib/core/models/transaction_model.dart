class TransactionModel {
  final String? id;
  final String title;
  final double amount;
  final String? categoryId; // UUID from Supabase
  final String category; // Label like 'Food'
  final String type; // 'income' or 'expense'
  final DateTime date;
  final String? note;
  final String? paymentMethod;
  final String? imageUrl; // Mapped to 'image_url'
  final String? userId; // Mapped to 'user_id'

  TransactionModel({
    this.id,
    required this.title,
    required this.amount,
    this.categoryId,
    required this.category,
    required this.type,
    required this.date,
    this.note,
    this.paymentMethod,
    this.imageUrl,
    this.userId,
  });

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'title': title,
      'amount': amount.toInt(),
      'category_id': categoryId,
      'category': category,
      'type': type
          .toLowerCase()
          .trim(), // Strict lowercase/trim for DB check constraint
      'date': date.toIso8601String(),
      'note': note,
      'payment_method': paymentMethod,
      'image_url': imageUrl,
      'user_id': userId,
    };
  }

  factory TransactionModel.fromMap(Map<String, dynamic> map) {
    return TransactionModel(
      id: map['id']?.toString(),
      title: map['title'] ?? '',
      amount: (map['amount'] as num?)?.toDouble() ?? 0.0,
      categoryId: map['category_id']?.toString(),
      category: map['category'] ?? 'Other',
      type: map['type']?.toString() ?? 'expense',
      date: map['date'] != null ? DateTime.parse(map['date']) : DateTime.now(),
      note: map['note'],
      paymentMethod: map['payment_method'] ?? 'Cash',
      imageUrl: map['image_url'],
      userId: map['user_id']?.toString(),
    );
  }

  TransactionModel copyWith({
    String? id,
    String? title,
    double? amount,
    String? categoryId,
    String? category,
    String? type,
    DateTime? date,
    String? note,
    String? paymentMethod,
    String? imageUrl,
    String? userId,
  }) {
    return TransactionModel(
      id: id ?? this.id,
      title: title ?? this.title,
      amount: amount ?? this.amount,
      categoryId: categoryId ?? this.categoryId,
      category: category ?? this.category,
      type: type ?? this.type,
      date: date ?? this.date,
      note: note ?? this.note,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      imageUrl: imageUrl ?? this.imageUrl,
      userId: userId ?? this.userId,
    );
  }
}
