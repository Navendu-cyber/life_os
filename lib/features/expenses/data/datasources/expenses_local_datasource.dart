import 'dart:convert';
import 'package:hive_flutter/hive_flutter.dart';
import '../../../../core/database/hive_service.dart';
import '../models/expense_model.dart';

class ExpensesLocalDataSource {
  final Box _expensesBox = HiveService.expensesBox;

  ExpensesLocalDataSource();

  /// Get all historical expenses
  Future<List<ExpenseModel>> getAllExpenses() async {
    final list = <ExpenseModel>[];
    for (final key in _expensesBox.keys) {
      final cached = _expensesBox.get(key);
      if (cached != null) {
        list.add(ExpenseModel.fromJson(jsonDecode(cached as String) as Map<String, dynamic>));
      }
    }
    // Sort by date descending by default
    list.sort((a, b) => b.date.compareTo(a.date));
    return list;
  }

  /// Save or update an expense
  Future<void> saveExpense(ExpenseModel expense) async {
    await _expensesBox.put(expense.id, jsonEncode(expense.toJson()));
  }

  /// Delete an expense
  Future<void> deleteExpense(String id) async {
    await _expensesBox.delete(id);
  }
}
