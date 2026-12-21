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

String formatLongDate(DateTime date) =>
    '${_weekdays[date.weekday - 1]}, ${date.day} ${_months[date.month - 1]}';

String formatShortWeekday(DateTime date) =>
    _weekdays[date.weekday - 1].substring(0, 3);

String formatShortDate(DateTime date) =>
    '${date.day} ${_months[date.month - 1].substring(0, 3)}';

String formatStreak(int days) {
  if (days <= 0) {
    return 'No streak yet';
  }
  if (days == 1) {
    return '1 day streak';
  }
  return '$days day streak';
}
