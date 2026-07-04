import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../domain/entities/task_instance.dart';
import '../../domain/entities/streak_record.dart';
import '../../domain/repositories/tasks_repository.dart';
import '../../../../core/constants/life_structure.dart';

// --- Events ---
abstract class TasksEvent extends Equatable {
  const TasksEvent();

  @override
  List<Object?> get props => [];
}

class LoadTasks extends TasksEvent {
  final DateTime date;

  const LoadTasks(this.date);

  @override
  List<Object?> get props => [date];
}

class UpdateTaskStatusEvent extends TasksEvent {
  final String id;
  final DateTime date;
  final TaskStatus status;
  final String notes;

  const UpdateTaskStatusEvent({
    required this.id,
    required this.date,
    required this.status,
    this.notes = '',
  });

  @override
  List<Object?> get props => [id, date, status, notes];
}

class MoveTaskToTomorrowEvent extends TasksEvent {
  final String id;
  final DateTime date;

  const MoveTaskToTomorrowEvent({
    required this.id,
    required this.date,
  });

  @override
  List<Object?> get props => [id, date];
}

class AddTaskEvent extends TasksEvent {
  final String title;
  final TaskCategory category;
  final DateTime date;
  final int? notificationHour;
  final int? notificationMinute;

  const AddTaskEvent({
    required this.title,
    required this.category,
    required this.date,
    this.notificationHour,
    this.notificationMinute,
  });

  @override
  List<Object?> get props => [title, category, date, notificationHour, notificationMinute];
}

class DeleteTaskEvent extends TasksEvent {
  final String id;
  final DateTime date;

  const DeleteTaskEvent({
    required this.id,
    required this.date,
  });

  @override
  List<Object?> get props => [id, date];
}

// --- States ---
abstract class TasksState extends Equatable {
  const TasksState();

  @override
  List<Object?> get props => [];
}

class TasksInitial extends TasksState {}

class TasksLoading extends TasksState {}

class TasksLoaded extends TasksState {
  final List<TaskInstance> tasks;
  final DateTime date;
  final List<StreakRecord> streaks;

  const TasksLoaded({
    required this.tasks,
    required this.date,
    required this.streaks,
  });

  @override
  List<Object?> get props => [tasks, date, streaks];
}

class TasksError extends TasksState {
  final String message;

  const TasksError(this.message);

  @override
  List<Object?> get props => [message];
}

// --- BLoC ---
class TasksBloc extends Bloc<TasksEvent, TasksState> {
  final TasksRepository repository;

  TasksBloc({required this.repository}) : super(TasksInitial()) {
    on<LoadTasks>(_onLoadTasks);
    on<UpdateTaskStatusEvent>(_onUpdateTaskStatus);
    on<MoveTaskToTomorrowEvent>(_onMoveTaskToTomorrow);
    on<AddTaskEvent>(_onAddTask);
    on<DeleteTaskEvent>(_onDeleteTask);
  }

  Future<void> _onLoadTasks(LoadTasks event, Emitter<TasksState> emit) async {
    emit(TasksLoading());
    try {
      final tasks = await repository.getTasksForDate(event.date);
      final streaks = await repository.getAllStreaks();
      emit(TasksLoaded(tasks: tasks, date: event.date, streaks: streaks));
    } catch (e) {
      emit(TasksError(e.toString()));
    }
  }

  Future<void> _onUpdateTaskStatus(UpdateTaskStatusEvent event, Emitter<TasksState> emit) async {
    try {
      await repository.updateTaskStatus(event.id, event.date, event.status, notes: event.notes);
      // Reload tasks for the same date
      final tasks = await repository.getTasksForDate(event.date);
      final streaks = await repository.getAllStreaks();
      emit(TasksLoaded(tasks: tasks, date: event.date, streaks: streaks));
    } catch (e) {
      emit(TasksError(e.toString()));
    }
  }

  Future<void> _onMoveTaskToTomorrow(MoveTaskToTomorrowEvent event, Emitter<TasksState> emit) async {
    try {
      await repository.moveTaskToTomorrow(event.id, event.date);
      // Reload tasks for the same date
      final tasks = await repository.getTasksForDate(event.date);
      final streaks = await repository.getAllStreaks();
      emit(TasksLoaded(tasks: tasks, date: event.date, streaks: streaks));
    } catch (e) {
      emit(TasksError(e.toString()));
    }
  }

  Future<void> _onAddTask(AddTaskEvent event, Emitter<TasksState> emit) async {
    try {
      await repository.addTask(
        title: event.title,
        category: event.category,
        date: event.date,
        notificationHour: event.notificationHour,
        notificationMinute: event.notificationMinute,
      );
      // Reload tasks for the same date
      final tasks = await repository.getTasksForDate(event.date);
      final streaks = await repository.getAllStreaks();
      emit(TasksLoaded(tasks: tasks, date: event.date, streaks: streaks));
    } catch (e) {
      emit(TasksError(e.toString()));
    }
  }

  Future<void> _onDeleteTask(DeleteTaskEvent event, Emitter<TasksState> emit) async {
    try {
      await repository.deleteTask(event.id, event.date);
      // Reload tasks for the same date
      final tasks = await repository.getTasksForDate(event.date);
      final streaks = await repository.getAllStreaks();
      emit(TasksLoaded(tasks: tasks, date: event.date, streaks: streaks));
    } catch (e) {
      emit(TasksError(e.toString()));
    }
  }
}
