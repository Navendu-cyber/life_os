import '../../domain/entities/streak_record.dart';
import '../../domain/entities/task_instance.dart';
import '../../domain/repositories/tasks_repository.dart';
import '../datasources/tasks_local_datasource.dart';
import '../models/task_instance_model.dart';
import '../models/streak_record_model.dart';
import '../../../../core/services/notification_service.dart';
import '../../../../core/constants/life_structure.dart';

class TasksRepositoryImpl implements TasksRepository {
  final TasksLocalDataSource localDataSource;

  TasksRepositoryImpl({required this.localDataSource});

  @override
  Future<List<TaskInstance>> getTasksForDate(DateTime date) async {
    return await localDataSource.getTasksForDate(date);
  }

  @override
  Future<void> updateTaskStatus(
    String id,
    DateTime date,
    TaskStatus status, {
    String notes = '',
  }) async {
    final currentTasks = await localDataSource.getTasksForDate(date);
    final index = currentTasks.indexWhere((t) => t.id == id);
    
    if (index != -1) {
      final updated = currentTasks[index].copyWith(
        status: status,
        notes: notes,
        completedAt: status == TaskStatus.completed ? DateTime.now() : null,
      );
      await localDataSource.updateTaskInstance(TaskInstanceModel.fromEntity(updated));

      if (status == TaskStatus.completed || status == TaskStatus.skipped || status == TaskStatus.movedToTomorrow) {
        await NotificationService.cancelTaskReminder(updated.id);
      } else if (status == TaskStatus.pending && updated.notificationHour != null && updated.notificationMinute != null) {
        await NotificationService.scheduleTaskReminder(
          taskId: updated.id,
          title: updated.customTitle ?? 'Task Reminder',
          date: updated.date,
          hour: updated.notificationHour!,
          minute: updated.notificationMinute!,
        );
      }

      await _recalculateStreaks();
    }
  }

  @override
  Future<void> moveTaskToTomorrow(String id, DateTime date) async {
    // Find the task on the current date
    final currentTasks = await localDataSource.getTasksForDate(date);
    final index = currentTasks.indexWhere((t) => t.id == id);
    if (index == -1) return;

    final task = currentTasks[index];
    
    // Mark as moved on the current date
    final updatedCurrent = task.copyWith(status: TaskStatus.movedToTomorrow);
    await localDataSource.updateTaskInstance(TaskInstanceModel.fromEntity(updatedCurrent));

    // Add to tomorrow's tasks
    final tomorrow = date.add(const Duration(days: 1));
    final tomorrowTasks = await localDataSource.getTasksForDate(tomorrow);
    
    // Make sure we don't add duplicate
    final tomorrowDateStr = '${tomorrow.year}-${tomorrow.month.toString().padLeft(2, '0')}-${tomorrow.day.toString().padLeft(2, '0')}';
    final newId = '${task.taskId}_moved_$tomorrowDateStr';
    
    if (!tomorrowTasks.any((t) => t.id == newId || t.taskId == task.taskId)) {
      final movedTask = TaskInstanceModel(
        id: newId,
        taskId: task.taskId,
        date: DateTime(tomorrow.year, tomorrow.month, tomorrow.day),
        status: TaskStatus.pending,
        notes: task.notes,
      );
      tomorrowTasks.add(movedTask);
      await localDataSource.saveTasksForDate(tomorrow, tomorrowTasks);
    }
    
    await _recalculateStreaks();
  }

  @override
  Future<void> addTask({
    required String title,
    required TaskCategory category,
    required DateTime date,
    int? notificationHour,
    int? notificationMinute,
  }) async {
    final customId = 'custom_${category.name}_${DateTime.now().millisecondsSinceEpoch}';
    final newTask = TaskInstanceModel(
      id: customId,
      taskId: customId,
      date: DateTime(date.year, date.month, date.day),
      status: TaskStatus.pending,
      notes: '',
      customTitle: title,
      customCategory: category.name,
      notificationHour: notificationHour,
      notificationMinute: notificationMinute,
    );
    await localDataSource.updateTaskInstance(newTask);

    if (notificationHour != null && notificationMinute != null) {
      await NotificationService.scheduleTaskReminder(
        taskId: customId,
        title: title,
        date: date,
        hour: notificationHour,
        minute: notificationMinute,
      );
    }

    await _recalculateStreaks();
  }

  @override
  Future<void> deleteTask(String id, DateTime date) async {
    final currentTasks = await localDataSource.getTasksForDate(date);
    currentTasks.removeWhere((t) => t.id == id);
    await localDataSource.saveTasksForDate(date, currentTasks);
    await NotificationService.cancelTaskReminder(id);
    await _recalculateStreaks();
  }

  @override
  Future<List<StreakRecord>> getAllStreaks() async {
    final models = await localDataSource.getAllStreaks();
    if (models.isEmpty) {
      // Initialize streaks for all categories
      await _recalculateStreaks();
      return await localDataSource.getAllStreaks();
    }
    return models;
  }

  @override
  Future<List<TaskInstance>> getCompletionHistory() async {
    return await localDataSource.getAllTaskInstances();
  }

  /// Recalculates streaks dynamically based on historical completions.
  Future<void> _recalculateStreaks() async {
    final allInstances = await localDataSource.getAllTaskInstances();
    
    // Group tasks by category and then by date string
    final categoryDates = <String, Map<String, List<TaskInstanceModel>>>{};
    
    for (final instance in allInstances) {
      String? categoryName;
      if (instance.customCategory != null) {
        categoryName = instance.customCategory;
      } else {
        final defIndex = LifeStructure.recurringTasks.indexWhere((t) => t.id == instance.taskId);
        if (defIndex != -1) {
          categoryName = LifeStructure.recurringTasks[defIndex].category.name;
        }
      }
      if (categoryName == null) continue;
      
      final dateStr = '${instance.date.year}-${instance.date.month.toString().padLeft(2, '0')}-${instance.date.day.toString().padLeft(2, '0')}';
      
      categoryDates.putIfAbsent(categoryName, () => {});
      categoryDates[categoryName]!.putIfAbsent(dateStr, () => []);
      categoryDates[categoryName]![dateStr]!.add(instance);
    }

    final today = DateTime.now();
    final todayMidnight = DateTime(today.year, today.month, today.day);

    for (final category in LifeStructure.allCategories) {
      final catName = category.name;
      final dateMap = categoryDates[catName] ?? {};
      
      int currentStreak = 0;
      int bestStreak = 0;
      DateTime? lastCompletedDate;

      // We scan backwards starting from today
      DateTime checkDate = todayMidnight;
      bool streakBroken = false;

      // Keep tracking back for up to 365 days or until streak is broken
      for (int i = 0; i < 365; i++) {
        final dateStr = '${checkDate.year}-${checkDate.month.toString().padLeft(2, '0')}-${checkDate.day.toString().padLeft(2, '0')}';
        
        // Check if tasks were scheduled for this category on this date
        // Note: For custom tasks, they are created by the user, but we base streaks
        // on whether any task for the category was scheduled or existed.
        final isScheduled = LifeStructure.recurringTasks.any(
          (def) => def.category == category && def.recurrence.appliesTo(checkDate)
        ) || (dateMap[dateStr]?.isNotEmpty ?? false);

        if (isScheduled) {
          final dayTasks = dateMap[dateStr] ?? [];
          
          if (dayTasks.isEmpty) {
            // No tasks recorded for a scheduled day
            if (checkDate == todayMidnight) {
              // If it's today, we don't break the streak yet, the user has time
            } else {
              // It's a past scheduled day, streak is broken
              streakBroken = true;
            }
          } else {
            // Check if all tasks for this day are either completed or skipped
            final allDone = dayTasks.every((t) => t.status == TaskStatus.completed || t.status == TaskStatus.skipped);
            final atLeastOneCompleted = dayTasks.any((t) => t.status == TaskStatus.completed);

            if (allDone && atLeastOneCompleted) {
              currentStreak++;
              lastCompletedDate ??= checkDate;
            } else {
              if (checkDate == todayMidnight) {
                // If today is not fully completed yet, don't break the streak,
                // but also don't increment it.
              } else {
                // Past scheduled day is not complete, streak breaks
                streakBroken = true;
              }
            }
          }
        }

        if (streakBroken) break;
        checkDate = checkDate.subtract(const Duration(days: 1));
      }

      // Read existing best streak to ensure we don't overwrite a historical record
      final existing = await localDataSource.getStreak(catName);
      bestStreak = currentStreak > existing.bestStreak ? currentStreak : existing.bestStreak;

      await localDataSource.saveStreak(StreakRecordModel(
        category: catName,
        currentStreak: currentStreak,
        bestStreak: bestStreak,
        lastCompletedDate: lastCompletedDate,
      ));
    }
  }
}
