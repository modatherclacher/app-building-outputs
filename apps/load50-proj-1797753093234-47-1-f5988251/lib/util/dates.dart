const List<String> _weekdays = <String>[
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
  'Sunday',
];

const List<String> _months = <String>[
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

DateTime dayOnly(DateTime date) => DateTime(date.year, date.month, date.day);

String dateKey(DateTime date) {
  final DateTime d = dayOnly(date);
  final String month = d.month.toString().padLeft(2, '0');
  final String day = d.day.toString().padLeft(2, '0');
  return '${d.year}-$month-$day';
}

bool isSameDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

String longDate(DateTime date) =>
    '${_weekdays[date.weekday - 1]}, ${date.day} ${_months[date.month - 1]}';

String shortWeekday(DateTime date) => _weekdays[date.weekday - 1].substring(0, 1);

String shortWeekdayName(DateTime date) =>
    _weekdays[date.weekday - 1].substring(0, 3);

List<DateTime> lastDays(int count, DateTime end) {
  final DateTime last = dayOnly(end);
  return List<DateTime>.generate(
    count,
    (int i) => last.subtract(Duration(days: count - 1 - i)),
  );
}
