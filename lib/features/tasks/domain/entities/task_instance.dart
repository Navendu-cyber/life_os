enum TaskStatus { pending, completed, skipped, movedToTomorrow }

class TaskInstance {
  final String id;
  final String taskId;
  final DateTime date;
  final TaskStatus status;
  final String notes;
  final DateTime? completedAt;
  final String? customTitle;
  final String? customCategory;
  final int? notificationHour;
  final int? notificationMinute;

  const TaskInstance({
    required this.id,
    required this.taskId,
    required this.date,
    required this.status,
    required this.notes,
    this.completedAt,
    this.customTitle,
    this.customCategory,
    this.notificationHour,
    this.notificationMinute,
  });

  TaskInstance copyWith({
    String? id,
    String? taskId,
    DateTime? date,
    TaskStatus? status,
    String? notes,
    DateTime? completedAt,
    String? customTitle,
    String? customCategory,
    int? notificationHour,
    int? notificationMinute,
  }) {
    return TaskInstance(
      id: id ?? this.id,
      taskId: taskId ?? this.taskId,
      date: date ?? this.date,
      status: status ?? this.status,
      notes: notes ?? this.notes,
      completedAt: completedAt ?? this.completedAt,
      customTitle: customTitle ?? this.customTitle,
      customCategory: customCategory ?? this.customCategory,
      notificationHour: notificationHour ?? this.notificationHour,
      notificationMinute: notificationMinute ?? this.notificationMinute,
    );
  }
}
