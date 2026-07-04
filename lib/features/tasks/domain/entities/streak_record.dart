class StreakRecord {
  final String category; // e.g. "workout", "cooking", "laundry", "flutter", or "overall"
  final int currentStreak;
  final int bestStreak;
  final DateTime? lastCompletedDate;

  const StreakRecord({
    required this.category,
    required this.currentStreak,
    required this.bestStreak,
    this.lastCompletedDate,
  });

  StreakRecord copyWith({
    String? category,
    int? currentStreak,
    int? bestStreak,
    DateTime? lastCompletedDate,
  }) {
    return StreakRecord(
      category: category ?? this.category,
      currentStreak: currentStreak ?? this.currentStreak,
      bestStreak: bestStreak ?? this.bestStreak,
      lastCompletedDate: lastCompletedDate ?? this.lastCompletedDate,
    );
  }
}
