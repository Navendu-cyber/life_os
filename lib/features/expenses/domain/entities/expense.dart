class Expense {
  final String id;
  final double amount;
  final String category;
  final String merchant;
  final String description;
  final DateTime date;
  final String paymentMethod;
  final String? receiptPath;
  final String? notes;

  const Expense({
    required this.id,
    required this.amount,
    required this.category,
    required this.merchant,
    required this.description,
    required this.date,
    required this.paymentMethod,
    this.receiptPath,
    this.notes,
  });

  Expense copyWith({
    String? id,
    double? amount,
    String? category,
    String? merchant,
    String? description,
    DateTime? date,
    String? paymentMethod,
    String? receiptPath,
    String? notes,
  }) {
    return Expense(
      id: id ?? this.id,
      amount: amount ?? this.amount,
      category: category ?? this.category,
      merchant: merchant ?? this.merchant,
      description: description ?? this.description,
      date: date ?? this.date,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      receiptPath: receiptPath ?? this.receiptPath,
      notes: notes ?? this.notes,
    );
  }
}
