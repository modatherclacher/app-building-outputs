/// Domain models for the habit tracker.
library;

/// Stable `yyyy-MM-dd` key for a calendar day.
String dateKey(DateTime day) =>
    '${day.year.toString().padLeft(4, '0')}-'
    '${day.month.toString().padLeft(2, '0')}-'
    '${day.day.toString().padLeft(2, '0')}';

const List<String> weekdayNames = [
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
  'Sunday',
];

const List<String> monthNames = [
  'January',
  'February',
  'March',
  'April',
  'May',
  'June',
  'July',
  'August',
  'September',
  'October',
  'November',
  'December',
];

/// A single habit with a completion history keyed by date.
class Habit {
  Habit({
    required this.id,
    required this.name,
    Map<String, bool>? completions,
  }) : completions = completions ?? <String, bool>{};

  final String id;
  final String name;

  /// Completed days, keyed by [dateKey]. Only completed days are stored.
  final Map<String, bool> completions;

  bool isDoneOn(DateTime day) => completions[dateKey(day)] ?? false;

  void setDoneOn(DateTime day, bool done) {
    if (done) {
      completions[dateKey(day)] = true;
    } else {
      completions.remove(dateKey(day));
    }
  }

  /// Consecutive completed days ending today (or yesterday if today is
  /// still unchecked, so an unfinished day never resets the streak).
  int streakFor(DateTime today) {
    var day = today;
    if (!isDoneOn(day)) {
      day = day.subtract(const Duration(days: 1));
      if (!isDoneOn(day)) return 0;
    }
    var count = 0;
    while (isDoneOn(day)) {
      count++;
      day = day.subtract(const Duration(days: 1));
    }
    return count;
  }
}
