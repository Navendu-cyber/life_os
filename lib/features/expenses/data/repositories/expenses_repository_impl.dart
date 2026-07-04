import '../../domain/entities/expense.dart';
import '../../domain/repositories/expenses_repository.dart';
import '../datasources/expenses_local_datasource.dart';
import '../models/expense_model.dart';

class ExpensesRepositoryImpl implements ExpensesRepository {
  final ExpensesLocalDataSource localDataSource;

  ExpensesRepositoryImpl({required this.localDataSource});

  @override
  Future<List<Expense>> getAllExpenses() async {
    return await localDataSource.getAllExpenses();
  }

  @override
  Future<void> saveExpense(Expense expense) async {
    await localDataSource.saveExpense(ExpenseModel.fromEntity(expense));
  }

  @override
  Future<void> deleteExpense(String id) async {
    await localDataSource.deleteExpense(id);
  }
}
