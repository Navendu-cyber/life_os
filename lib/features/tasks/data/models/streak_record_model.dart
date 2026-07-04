import '../../domain/entities/streak_record.dart';

class StreakRecordModel extends StreakRecord {
  const StreakRecordModel({
    required super.category,
    required super.currentStreak,
    required super.bestStreak,
    super.lastCompletedDate,
  });

  factory StreakRecordModel.fromJson(Map<String, dynamic> json) {
    return StreakRecordModel(
      category: json['category'] as String,
      currentStreak: json['currentStreak'] as int? ?? 0,
      bestStreak: json['bestStreak'] as int? ?? 0,
      lastCompletedDate: json['lastCompletedDate'] != null
          ? DateTime.parse(json['lastCompletedDate'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'category': category,
      'currentStreak': currentStreak,
      'bestStreak': bestStreak,
      'lastCompletedDate': lastCompletedDate?.toIso8601String(),
    };
  }

  factory StreakRecordModel.fromEntity(StreakRecord entity) {
    return StreakRecordModel(
      category: entity.category,
      currentStreak: entity.currentStreak,
      bestStreak: entity.bestStreak,
      lastCompletedDate: entity.lastCompletedDate,
    );
  }
}
