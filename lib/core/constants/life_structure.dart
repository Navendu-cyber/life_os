import 'package:flutter/material.dart';
import 'app_colors.dart';

/// The 9 fixed life-areas. Deliberately NOT stored in the database and NOT
/// user-editable in the UI — this app models one specific, fixed routine.
/// To change the routine itself, edit this file.
enum TaskCategory {
  work,
  flutter,
  bca,
  embeddedSystems,
  workout,
  cooking,
  laundry,
  contentCreation,
  reading;

  String get label {
    switch (this) {
      case TaskCategory.work:
        return 'Work';
      case TaskCategory.flutter:
        return 'Flutter';
      case TaskCategory.bca:
        return 'BCA';
      case TaskCategory.embeddedSystems:
        return 'Embedded Systems';
      case TaskCategory.workout:
        return 'Workout';
      case TaskCategory.cooking:
        return 'Cooking';
      case TaskCategory.laundry:
        return 'Laundry';
      case TaskCategory.contentCreation:
        return 'Content Creation';
      case TaskCategory.reading:
        return 'Reading';
    }
  }

  Color get color => AppColors.taskCategoryColors[name]!;

  IconData get icon {
    switch (this) {
      case TaskCategory.work:
        return Icons.work_outline_rounded;
      case TaskCategory.flutter:
        return Icons.flutter_dash_rounded;
      case TaskCategory.bca:
        return Icons.school_outlined;
      case TaskCategory.embeddedSystems:
        return Icons.memory_rounded;
      case TaskCategory.workout:
        return Icons.fitness_center_rounded;
      case TaskCategory.cooking:
        return Icons.restaurant_outlined;
      case TaskCategory.laundry:
        return Icons.local_laundry_service_outlined;
      case TaskCategory.contentCreation:
        return Icons.videocam_outlined;
      case TaskCategory.reading:
        return Icons.menu_book_outlined;
    }
  }
}

/// How often a recurring task definition should generate a TaskInstance.
enum RecurrenceType { daily, weekly }

class RecurrenceRule {
  final RecurrenceType type;

  /// Only used when [type] is [RecurrenceType.weekly].
  /// Uses DateTime weekday values: 1 = Monday ... 7 = Sunday.
  final Set<int> weekdays;

  const RecurrenceRule.daily()
      : type = RecurrenceType.daily,
        weekdays = const {};

  const RecurrenceRule.weekly(this.weekdays) : type = RecurrenceType.weekly;

  bool appliesTo(DateTime date) {
    switch (type) {
      case RecurrenceType.daily:
        return true;
      case RecurrenceType.weekly:
        return weekdays.contains(date.weekday);
    }
  }
}

/// A single recurring task definition. Stable, hand-authored, and the only
/// source of truth for "what tasks exist". At runtime, TaskInstanceGenerator
/// turns these into concrete TaskInstance rows for whichever dates apply.
class RecurringTaskDef {
  final String id;
  final String title;
  final TaskCategory category;
  final RecurrenceRule recurrence;

  const RecurringTaskDef({
    required this.id,
    required this.title,
    required this.category,
    required this.recurrence,
  });
}

/// The fixed routine. Edit here to change what LifeOS tracks —
/// there is intentionally no in-app UI for this.
class LifeStructure {
  LifeStructure._();

  static const List<RecurringTaskDef> recurringTasks = [];

  /// Returns the recurring task definitions that apply to [date].
  static List<RecurringTaskDef> definitionsForDate(DateTime date) {
    return recurringTasks.where((def) => def.recurrence.appliesTo(date)).toList();
  }

  static List<TaskCategory> get allCategories => TaskCategory.values;
}
