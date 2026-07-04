import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../domain/entities/expense.dart';
import '../../domain/repositories/expenses_repository.dart';

// --- Events ---
abstract class ExpensesEvent extends Equatable {
  const ExpensesEvent();

  @override
  List<Object?> get props => [];
}

class LoadExpenses extends ExpensesEvent {}

class AddExpenseEvent extends ExpensesEvent {
  final Expense expense;

  const AddExpenseEvent(this.expense);

  @override
  List<Object?> get props => [expense];
}

class DeleteExpenseEvent extends ExpensesEvent {
  final String id;

  const DeleteExpenseEvent(this.id);

  @override
  List<Object?> get props => [id];
}

// --- States ---
abstract class ExpensesState extends Equatable {
  const ExpensesState();

  @override
  List<Object?> get props => [];
}

class ExpensesInitial extends ExpensesState {}

class ExpensesLoading extends ExpensesState {}

class ExpensesLoaded extends ExpensesState {
  final List<Expense> expenses;

  const ExpensesLoaded({required this.expenses});

  @override
  List<Object?> get props => [expenses];
}

class ExpensesError extends ExpensesState {
  final String message;

  const ExpensesError(this.message);

  @override
  List<Object?> get props => [message];
}

// --- BLoC ---
class ExpensesBloc extends Bloc<ExpensesEvent, ExpensesState> {
  final ExpensesRepository repository;

  ExpensesBloc({required this.repository}) : super(ExpensesInitial()) {
    on<LoadExpenses>(_onLoadExpenses);
    on<AddExpenseEvent>(_onAddExpense);
    on<DeleteExpenseEvent>(_onDeleteExpense);
  }

  Future<void> _onLoadExpenses(LoadExpenses event, Emitter<ExpensesState> emit) async {
    emit(ExpensesLoading());
    try {
      final expenses = await repository.getAllExpenses();
      emit(ExpensesLoaded(expenses: expenses));
    } catch (e) {
      emit(ExpensesError(e.toString()));
    }
  }

  Future<void> _onAddExpense(AddExpenseEvent event, Emitter<ExpensesState> emit) async {
    try {
      await repository.saveExpense(event.expense);
      final expenses = await repository.getAllExpenses();
      emit(ExpensesLoaded(expenses: expenses));
    } catch (e) {
      emit(ExpensesError(e.toString()));
    }
  }

  Future<void> _onDeleteExpense(DeleteExpenseEvent event, Emitter<ExpensesState> emit) async {
    try {
      await repository.deleteExpense(event.id);
      final expenses = await repository.getAllExpenses();
      emit(ExpensesLoaded(expenses: expenses));
    } catch (e) {
      emit(ExpensesError(e.toString()));
    }
  }
}
