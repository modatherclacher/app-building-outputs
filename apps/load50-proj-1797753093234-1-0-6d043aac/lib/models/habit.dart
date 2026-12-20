DateTime dateOnly(DateTime value) => DateTime(value.year, value.month, value.day);

String dateKey(DateTime value) {
  final day = dateOnly(value);
  final month = day.month.toString().padLeft(2, '0');
  final date = day.day.toString().padLeft(2, '0');
  return '${day.year}-$month-$date';
}

const List<int> allWeekdays = [1, 2, 3, 4, 5, 6, 7];
const List<int> weekdayDays = [1, 2, 3, 4, 5];
const List<int> weekendDays = [6, 7];

const Map<int, String> weekdayShortNames = {
  1: 'Mon',
  2: 'Tue',
  3: 'Wed',
  4: 'Thu',
  5: 'Fri',
  6: 'Sat',
  7: 'Sun',
};

const Map<int, String> weekdaySingleLetters = {
  1: 'M',
  2: 'T',
  3: 'W',
  4: 'T',
  5: 'F',
  6: 'S',
  7: 'S',
};

const List<String> weekdayFullNames = [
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

String formatFullDate(DateTime date) {
  return '${weekdayFullNames[date.weekday - 1]}, ${monthNames[date.month - 1]} ${date.day}';
}

bool isWeekdaySet(Set<int> days, List<int> expected) {
  return days.length == expected.length && days.containsAll(expected);
}

String scheduleLabel(Set<int> weekdays) {
  if (weekdays.length == 7) {
    return 'Every day';
  }
  if (isWeekdaySet(weekdays, weekdayDays)) {
    return 'Weekdays';
  }
  if (isWeekdaySet(weekdays, weekendDays)) {
    return 'Weekends';
  }
  final sorted = weekdays.toList()..sort();
  return sorted.map((day) => weekdayShortNames[day] ?? '').join(', ');
}

String streakLabel(int days) {
  if (days <= 0) {
    return 'No streak yet';
  }
  if (days == 1) {
    return '1 day streak';
  }
  return '$days day streak';
}

class Habit {
  Habit({
    required this.id,
    required this.name,
    required this.iconKey,
    required this.colorIndex,
    required Set<int> weekdays,
    required DateTime createdAt,
  })  : weekdays = Set.unmodifiable(weekdays),
        createdAt = dateOnly(createdAt);

  final String id;
  final String name;
  final String iconKey;
  final int colorIndex;
  final Set<int> weekdays;
  final DateTime createdAt;

  bool isScheduledOn(DateTime day) => weekdays.contains(day.weekday);

  Habit copyWith({
    String? name,
    String? iconKey,
    int? colorIndex,
    Set<int>? weekdays,
  }) {
    return Habit(
      id: id,
      name: name ?? this.name,
      iconKey: iconKey ?? this.iconKey,
      colorIndex: colorIndex ?? this.colorIndex,
      weekdays: weekdays ?? this.weekdays,
      createdAt: createdAt,
    );
  }
}
