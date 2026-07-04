import '../entities/task_instance.dart';
import '../entities/streak_record.dart';
import '../../../../core/constants/life_structure.dart';

abstract class TasksRepository {
  Future<List<TaskInstance>> getTasksForDate(DateTime date);

  Future<void> updateTaskStatus(
    String id,
    DateTime date,
    TaskStatus status, {
    String notes = '',
  });

  Future<void> moveTaskToTomorrow(String id, DateTime date);

  Future<List<StreakRecord>> getAllStreaks();

  Future<List<TaskInstance>> getCompletionHistory();

  Future<void> addTask({
    required String title,
    required TaskCategory category,
    required DateTime date,
    int? notificationHour,
    int? notificationMinute,
  });

  Future<void> deleteTask(String id, DateTime date);
}
