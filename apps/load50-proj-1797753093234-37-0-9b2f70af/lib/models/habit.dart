import '../utils/date_helpers.dart';

class Habit {
  Habit({
    required this.id,
    required this.name,
    required this.emoji,
    required this.createdAt,
    Set<String>? completedDates,
  }) : completedDates = completedDates ?? <String>{};

  final String id;
  String name;
  String emoji;
  final DateTime createdAt;
  final Set<String> completedDates;

  bool isCompletedOn(DateTime date) => completedDates.contains(dateKey(date));

  void toggleOn(DateTime date) {
    final String key = dateKey(date);
    if (!completedDates.add(key)) {
      completedDates.remove(key);
    }
  }

  void completeOn(DateTime date) {
    completedDates.add(dateKey(date));
  }

  void uncompleteOn(DateTime date) {
    completedDates.remove(dateKey(date));
  }

  int currentStreak(DateTime now) {
    DateTime cursor = dateOnly(now);
    if (!isCompletedOn(cursor)) {
      cursor = cursor.subtract(const Duration(days: 1));
    }
    int streak = 0;
    while (isCompletedOn(cursor)) {
      streak += 1;
      cursor = cursor.subtract(const Duration(days: 1));
    }
    return streak;
  }

  int bestStreak() {
    if (completedDates.isEmpty) {
      return 0;
    }
    final List<String> sorted = completedDates.toList()..sort();
    int best = 1;
    int run = 1;
    DateTime? previous;
    for (final String key in sorted) {
      final DateTime day = _parseKey(key);
      if (previous != null && day.difference(previous).inDays == 1) {
        run += 1;
      } else {
        run = 1;
      }
      if (run > best) {
        best = run;
      }
      previous = day;
    }
    return best;
  }

  int completionsInLastWeek(DateTime now) {
    int total = 0;
    final DateTime today = dateOnly(now);
    for (int offset = 0; offset < 7; offset += 1) {
      if (isCompletedOn(today.subtract(Duration(days: offset)))) {
        total += 1;
      }
    }
    return total;
  }

  DateTime _parseKey(String key) {
    final List<String> parts = key.split('-');
    return DateTime(
      int.parse(parts[0]),
      int.parse(parts[1]),
      int.parse(parts[2]),
    );
  }
}
