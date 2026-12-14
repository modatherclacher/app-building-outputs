/// Formats a [DateTime] as a stable `yyyy-mm-dd` key.
String dateKey(DateTime date) {
  final month = date.month.toString().padLeft(2, '0');
  final day = date.day.toString().padLeft(2, '0');
  return '${date.year}-$month-$day';
}

/// Removes the time component from a [DateTime].
DateTime dateOnly(DateTime date) => DateTime(date.year, date.month, date.day);

/// A single habit that can be checked off on any day.
class Habit {
  Habit({
    required this.id,
    required this.name,
    required this.emoji,
    Set<String>? completedDates,
  }) : completedDates = completedDates ?? <String>{};

  final String id;
  String name;
  String emoji;

  /// Day keys (`yyyy-mm-dd`) on which the habit was completed.
  final Set<String> completedDates;

  bool isCompletedOn(DateTime date) => completedDates.contains(dateKey(date));

  void toggleOn(DateTime date) {
    final key = dateKey(date);
    if (!completedDates.remove(key)) {
      completedDates.add(key);
    }
  }

  /// Number of consecutive completed days ending today (or yesterday if today
  /// has not been checked off yet).
  int currentStreak(DateTime reference) {
    var day = dateOnly(reference);
    if (!isCompletedOn(day)) {
      day = day.subtract(const Duration(days: 1));
    }
    var streak = 0;
    while (isCompletedOn(day)) {
      streak++;
      day = day.subtract(const Duration(days: 1));
    }
    return streak;
  }
}
