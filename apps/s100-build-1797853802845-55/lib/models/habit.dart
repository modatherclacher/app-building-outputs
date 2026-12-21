import '../utils/formatters.dart';

class Habit {
  Habit({
    required this.id,
    required this.name,
    required this.emoji,
    required this.createdAt,
    Set<String>? completedDays,
  }) : completedDays = completedDays ?? <String>{};

  final String id;
  final String name;
  final String emoji;
  final DateTime createdAt;
  final Set<String> completedDays;

  bool isDoneOn(DateTime day) => completedDays.contains(dayKey(day));

  /// Flips completion for [day] and returns the new completed state.
  bool toggleOn(DateTime day) {
    final key = dayKey(day);
    if (completedDays.contains(key)) {
      completedDays.remove(key);
      return false;
    }
    completedDays.add(key);
    return true;
  }

  int get totalCheckIns => completedDays.length;

  /// Number of consecutive completed days ending today, or yesterday when
  /// today has not been checked off yet.
  int currentStreak(DateTime now) {
    var day = dateOnly(now);
    if (!isDoneOn(day)) {
      day = DateTime(day.year, day.month, day.day - 1);
    }
    var streak = 0;
    while (isDoneOn(day)) {
      streak++;
      day = DateTime(day.year, day.month, day.day - 1);
    }
    return streak;
  }
}
