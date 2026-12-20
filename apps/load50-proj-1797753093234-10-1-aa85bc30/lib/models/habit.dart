import '../utils/dates.dart';

class Habit {
  Habit({
    required this.id,
    required this.name,
    required this.emoji,
    Set<String>? completedKeys,
  }) : completedKeys = completedKeys ?? <String>{};

  final String id;
  final String name;
  final String emoji;
  final Set<String> completedKeys;

  static String keyFor(DateTime day) {
    final date = dateOnly(day);
    final month = date.month.toString().padLeft(2, '0');
    final dayPart = date.day.toString().padLeft(2, '0');
    return '${date.year}-$month-$dayPart';
  }

  bool isDoneOn(DateTime day) => completedKeys.contains(keyFor(day));

  void setDone(DateTime day, bool done) {
    if (done) {
      completedKeys.add(keyFor(day));
    } else {
      completedKeys.remove(keyFor(day));
    }
  }

  int streak(DateTime today) {
    var day = dateOnly(today);
    if (!isDoneOn(day)) {
      day = addDays(day, -1);
    }
    var count = 0;
    while (isDoneOn(day)) {
      count++;
      day = addDays(day, -1);
    }
    return count;
  }

  int completedInLastDays(DateTime today, int days) {
    var count = 0;
    final end = dateOnly(today);
    for (var i = 0; i < days; i++) {
      if (isDoneOn(addDays(end, -i))) {
        count++;
      }
    }
    return count;
  }
}
