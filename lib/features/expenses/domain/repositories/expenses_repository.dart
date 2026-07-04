import '../entities/expense.dart';

abstract class ExpensesRepository {
  Future<List<Expense>> getAllExpenses();
  Future<void> saveExpense(Expense expense);
  Future<void> deleteExpense(String id);
}
