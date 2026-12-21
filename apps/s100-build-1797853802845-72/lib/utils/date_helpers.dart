const List<String> _weekdaysLong = <String>[
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
  'Sunday',
];

const List<String> _weekdaysShort = <String>[
  'Mon',
  'Tue',
  'Wed',
  'Thu',
  'Fri',
  'Sat',
  'Sun',
];

const List<String> _monthsLong = <String>[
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

String dayKey(DateTime date) {
  final String month = date.month.toString().padLeft(2, '0');
  final String day = date.day.toString().padLeft(2, '0');
  return '${date.year}-$month-$day';
}

DateTime dateOnly(DateTime date) => DateTime(date.year, date.month, date.day);

DateTime addDays(DateTime date, int days) {
  return DateTime(date.year, date.month, date.day + days);
}

bool isSameDay(DateTime a, DateTime b) {
  return a.year == b.year && a.month == b.month && a.day == b.day;
}

List<DateTime> lastNDays(int count, {DateTime? end}) {
  final DateTime last = dateOnly(end ?? DateTime.now());
  return List<DateTime>.generate(
    count,
    (int index) => addDays(last, index - (count - 1)),
  );
}

String fullDate(DateTime date) {
  return '${_weekdaysLong[date.weekday - 1]}, '
      '${_monthsLong[date.month - 1]} ${date.day}';
}

String shortDate(DateTime date) {
  return '${_weekdaysShort[date.weekday - 1]} ${date.day}';
}

String weekdayLetter(DateTime date) {
  return _weekdaysLong[date.weekday - 1].substring(0, 1);
}
