import '../../domain/entities/task_instance.dart';

class TaskInstanceModel extends TaskInstance {
  const TaskInstanceModel({
    required super.id,
    required super.taskId,
    required super.date,
    required super.status,
    required super.notes,
    super.completedAt,
    super.customTitle,
    super.customCategory,
    super.notificationHour,
    super.notificationMinute,
  });

  factory TaskInstanceModel.fromJson(Map<String, dynamic> json) {
    return TaskInstanceModel(
      id: json['id'] as String,
      taskId: json['taskId'] as String,
      date: DateTime.parse(json['date'] as String),
      status: TaskStatus.values.firstWhere(
        (e) => e.name == json['status'],
        orElse: () => TaskStatus.pending,
      ),
      notes: json['notes'] as String? ?? '',
      completedAt: json['completedAt'] != null
          ? DateTime.parse(json['completedAt'] as String)
          : null,
      customTitle: json['customTitle'] as String?,
      customCategory: json['customCategory'] as String?,
      notificationHour: json['notificationHour'] as int?,
      notificationMinute: json['notificationMinute'] as int?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'taskId': taskId,
      'date': date.toIso8601String(),
      'status': status.name,
      'notes': notes,
      'completedAt': completedAt?.toIso8601String(),
      'customTitle': customTitle,
      'customCategory': customCategory,
      'notificationHour': notificationHour,
      'notificationMinute': notificationMinute,
    };
  }

  factory TaskInstanceModel.fromEntity(TaskInstance entity) {
    return TaskInstanceModel(
      id: entity.id,
      taskId: entity.taskId,
      date: entity.date,
      status: entity.status,
      notes: entity.notes,
      completedAt: entity.completedAt,
      customTitle: entity.customTitle,
      customCategory: entity.customCategory,
      notificationHour: entity.notificationHour,
      notificationMinute: entity.notificationMinute,
    );
  }
}
