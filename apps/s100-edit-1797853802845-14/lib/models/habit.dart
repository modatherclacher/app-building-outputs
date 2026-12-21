import '../utils/dates.dart';

class Habit {
  Habit({
    required this.id,
    required this.name,
    required this.emoji,
    Set<String>? completedDates,
  }) : _completedDates = <String>{...?completedDates};

  final String id;
  final String name;
  final String emoji;
  final Set<String> _completedDates;

  int get totalCheckIns => _completedDates.length;

  bool isDoneOn(DateTime date) => _completedDates.contains(dateKey(date));

  bool toggle(DateTime date) {
    final String key = dateKey(date);
    if (_completedDates.remove(key)) {
      return false;
    }
    _completedDates.add(key);
    return true;
  }

  List<bool> lastDays(DateTime today, int count) {
    final DateTime end = dayOnly(today);
    return List<bool>.generate(
      count,
      (int index) => isDoneOn(addDays(end, index - count + 1)),
    );
  }

  int currentStreak(DateTime today) {
    DateTime cursor = dayOnly(today);
    if (!isDoneOn(cursor)) {
      cursor = addDays(cursor, -1);
    }
    int streak = 0;
    while (isDoneOn(cursor) && streak < 3650) {
      streak += 1;
      cursor = addDays(cursor, -1);
    }
    return streak;
  }

  int completionsInLastDays(DateTime today, int days) {
    final DateTime end = dayOnly(today);
    int count = 0;
    for (int index = 0; index < days; index++) {
      if (isDoneOn(addDays(end, -index))) {
        count += 1;
      }
    }
    return count;
  }
}
