import 'package:hive_flutter/hive_flutter.dart';

/// Service wrapper for managing our offline-first Hive storage boxes.
/// Since we store data as JSON Maps to eliminate build_runner and code-generation,
/// this service opens standard Boxes to hold configurations, tasks, streaks, and expenses.
class HiveService {
  HiveService._();

  static const String settingsBoxName = 'settings_box';
  static const String tasksBoxName = 'tasks_box';
  static const String streaksBoxName = 'streaks_box';
  static const String expensesBoxName = 'expenses_box';

  /// Initializes Hive and opens all boxes.
  static Future<void> init() async {
    await Hive.initFlutter();
    
    await Future.wait([
      Hive.openBox(settingsBoxName),
      Hive.openBox(tasksBoxName),
      Hive.openBox(streaksBoxName),
      Hive.openBox(expensesBoxName),
    ]);
  }

  static Box get settingsBox => Hive.box(settingsBoxName);
  static Box get tasksBox => Hive.box(tasksBoxName);
  static Box get streaksBox => Hive.box(streaksBoxName);
  static Box get expensesBox => Hive.box(expensesBoxName);

  /// Helper to clear all databases for the Reset feature.
  static Future<void> clearAll() async {
    await Future.wait([
      settingsBox.clear(),
      tasksBox.clear(),
      streaksBox.clear(),
      expensesBox.clear(),
    ]);
  }
}
