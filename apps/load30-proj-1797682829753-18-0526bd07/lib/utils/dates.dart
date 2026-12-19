const List<String> _weekdayNames = [
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
  'Sunday',
];

const List<String> _monthNames = [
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

DateTime dateOnly(DateTime date) =>
    DateTime.utc(date.year, date.month, date.day);

String dayKey(DateTime date) {
  final month = date.month.toString().padLeft(2, '0');
  final day = date.day.toString().padLeft(2, '0');
  return '${date.year}-$month-$day';
}

DateTime parseDayKey(String key) {
  final parts = key.split('-');
  return DateTime.utc(
    int.parse(parts[0]),
    int.parse(parts[1]),
    int.parse(parts[2]),
  );
}

DateTime addDays(DateTime date, int days) =>
    DateTime.utc(date.year, date.month, date.day + days);

String formatLongDate(DateTime date) {
  final weekday = _weekdayNames[date.weekday - 1];
  final month = _monthNames[date.month - 1];
  return '$weekday, $month ${date.day}';
}

String formatShortDate(DateTime date) {
  final month = _monthNames[date.month - 1].substring(0, 3);
  return '$month ${date.day}';
}

String weekdayInitial(DateTime date) =>
    _weekdayNames[date.weekday - 1].substring(0, 1);

String formatDayMonth(DateTime date) {
  final month = _monthNames[date.month - 1].substring(0, 3);
  return '$month ${date.day}';
}
