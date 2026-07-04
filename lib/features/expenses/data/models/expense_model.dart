import '../../domain/entities/expense.dart';

class ExpenseModel extends Expense {
  const ExpenseModel({
    required super.id,
    required super.amount,
    required super.category,
    required super.merchant,
    required super.description,
    required super.date,
    required super.paymentMethod,
    super.receiptPath,
    super.notes,
  });

  factory ExpenseModel.fromJson(Map<String, dynamic> json) {
    return ExpenseModel(
      id: json['id'] as String,
      amount: (json['amount'] as num).toDouble(),
      category: json['category'] as String,
      merchant: json['merchant'] as String? ?? '',
      description: json['description'] as String? ?? '',
      date: DateTime.parse(json['date'] as String),
      paymentMethod: json['paymentMethod'] as String? ?? 'UPI',
      receiptPath: json['receiptPath'] as String?,
      notes: json['notes'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'amount': amount,
      'category': category,
      'merchant': merchant,
      'description': description,
      'date': date.toIso8601String(),
      'paymentMethod': paymentMethod,
      'receiptPath': receiptPath,
      'notes': notes,
    };
  }

  factory ExpenseModel.fromEntity(Expense entity) {
    return ExpenseModel(
      id: entity.id,
      amount: entity.amount,
      category: entity.category,
      merchant: entity.merchant,
      description: entity.description,
      date: entity.date,
      paymentMethod: entity.paymentMethod,
      receiptPath: entity.receiptPath,
      notes: entity.notes,
    );
  }
}
