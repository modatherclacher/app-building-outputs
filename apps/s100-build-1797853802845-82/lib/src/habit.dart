import 'date_labels.dart';

class Habit {
  Habit({
    required this.id,
    required this.name,
    required this.emoji,
    required this.createdOn,
    Set<String>? completedDays,
  }) : completedDays = completedDays ?? <String>{};

  final String id;
  final String name;
  final String emoji;
  final DateTime createdOn;
  final Set<String> completedDays;

  bool isDoneOn(DateTime day) {
    return completedDays.contains(dayKey(day));
  }

  int streakFor(DateTime today) {
    DateTime cursor = dateOnly(today);
    if (!isDoneOn(cursor)) {
      cursor = addDays(cursor, -1);
    }

    int count = 0;
    while (isDoneOn(cursor) && count < 3660) {
      count++;
      cursor = addDays(cursor, -1);
    }
    return count;
  }

  int completionsInLastDays(DateTime today, int days) {
    int count = 0;
    for (int index = 0; index < days; index++) {
      if (isDoneOn(addDays(today, -index))) {
        count++;
      }
    }
    return count;
  }
}
