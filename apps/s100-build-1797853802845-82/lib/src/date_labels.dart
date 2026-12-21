const List<String> _monthNames = <String>[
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

const List<String> _weekdayNames = <String>[
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
  'Sunday',
];

const List<String> _weekdayShort = <String>[
  'Mon',
  'Tue',
  'Wed',
  'Thu',
  'Fri',
  'Sat',
  'Sun',
];

const List<String> _weekdayInitial = <String>[
  'M',
  'T',
  'W',
  'T',
  'F',
  'S',
  'S',
];

DateTime dateOnly(DateTime value) {
  return DateTime(value.year, value.month, value.day);
}

DateTime addDays(DateTime value, int days) {
  return DateTime(value.year, value.month, value.day + days);
}

String dayKey(DateTime value) {
  final String year = value.year.toString().padLeft(4, '0');
  final String month = value.month.toString().padLeft(2, '0');
  final String day = value.day.toString().padLeft(2, '0');
  return '$year-$month-$day';
}

String longDate(DateTime value) {
  return '${_weekdayNames[value.weekday - 1]}, '
      '${_monthNames[value.month - 1]} ${value.day}';
}

String shortDate(DateTime value) {
  return '${_weekdayShort[value.weekday - 1]}, '
      '${_monthNames[value.month - 1]} ${value.day}';
}

String weekdayInitial(DateTime value) {
  return _weekdayInitial[value.weekday - 1];
}

String weekdayShort(DateTime value) {
  return _weekdayShort[value.weekday - 1];
}
