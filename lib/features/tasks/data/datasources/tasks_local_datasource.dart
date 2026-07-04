import 'dart:convert';
import 'package:hive_flutter/hive_flutter.dart';
import '../../../../core/constants/life_structure.dart';
import '../../../../core/database/hive_service.dart';
import '../models/task_instance_model.dart';
import '../models/streak_record_model.dart';
import '../../domain/entities/task_instance.dart';

class TasksLocalDataSource {
  final Box _tasksBox = HiveService.tasksBox;
  final Box _streaksBox = HiveService.streaksBox;

  TasksLocalDataSource();

  String _formatDate(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }

  /// Get tasks for a specific date, generating them if they don't exist yet.
  Future<List<TaskInstanceModel>> getTasksForDate(DateTime date) async {
    final dateStr = _formatDate(date);
    
    // Look up in Hive
    final cached = _tasksBox.get(dateStr);
    if (cached != null) {
      final List<dynamic> list = jsonDecode(cached as String);
      return list.map((item) => TaskInstanceModel.fromJson(item as Map<String, dynamic>)).toList();
    }

    // Generate instances from LifeStructure
    final definitions = LifeStructure.definitionsForDate(date);
    final generated = definitions.map((def) {
      return TaskInstanceModel(
        id: '${def.id}_$dateStr',
        taskId: def.id,
        date: DateTime(date.year, date.month, date.day),
        status: TaskStatus.pending,
        notes: '',
      );
    }).toList();

    // Only save if it's not a future date, or if it has tasks
    if (generated.isNotEmpty) {
      await saveTasksForDate(date, generated);
    }
    
    return generated;
  }

  /// Save tasks for a specific date
  Future<void> saveTasksForDate(DateTime date, List<TaskInstanceModel> tasks) async {
    final dateStr = _formatDate(date);
    final jsonStr = jsonEncode(tasks.map((t) => t.toJson()).toList());
    await _tasksBox.put(dateStr, jsonStr);
  }

  /// Update a single task instance
  Future<void> updateTaskInstance(TaskInstanceModel task) async {
    final currentTasks = await getTasksForDate(task.date);
    
    final index = currentTasks.indexWhere((t) => t.id == task.id);
    if (index != -1) {
      currentTasks[index] = task;
    } else {
      currentTasks.add(task);
    }
    
    await saveTasksForDate(task.date, currentTasks);
  }

  /// Get streak record for a category
  Future<StreakRecordModel> getStreak(String category) async {
    final cached = _streaksBox.get(category);
    if (cached != null) {
      return StreakRecordModel.fromJson(jsonDecode(cached as String) as Map<String, dynamic>);
    }
    return StreakRecordModel(
      category: category,
      currentStreak: 0,
      bestStreak: 0,
    );
  }

  /// Save streak record for a category
  Future<void> saveStreak(StreakRecordModel streak) async {
    await _streaksBox.put(streak.category, jsonEncode(streak.toJson()));
  }

  /// Get all streak records
  Future<List<StreakRecordModel>> getAllStreaks() async {
    final list = <StreakRecordModel>[];
    for (final key in _streaksBox.keys) {
      final cached = _streaksBox.get(key);
      if (cached != null) {
        list.add(StreakRecordModel.fromJson(jsonDecode(cached as String) as Map<String, dynamic>));
      }
    }
    return list;
  }

  /// Get all completed task instances historically (for statistics)
  Future<List<TaskInstanceModel>> getAllTaskInstances() async {
    final all = <TaskInstanceModel>[];
    for (final key in _tasksBox.keys) {
      final cached = _tasksBox.get(key);
      if (cached != null) {
        final List<dynamic> list = jsonDecode(cached as String);
        all.addAll(list.map((item) => TaskInstanceModel.fromJson(item as Map<String, dynamic>)));
      }
    }
    return all;
  }
}
