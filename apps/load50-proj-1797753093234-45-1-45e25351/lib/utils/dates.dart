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

const List<String> _weekdayNarrow = <String>[
  'M',
  'T',
  'W',
  'T',
  'F',
  'S',
  'S',
];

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

String formatLongDate(DateTime date) {
  return '${_weekdayNames[date.weekday - 1]}, ${_monthNames[date.month - 1]} ${date.day}';
}

String weekdayShort(DateTime date) => _weekdayShort[date.weekday - 1];

String weekdayNarrow(DateTime date) => _weekdayNarrow[date.weekday - 1];

String weekdayLong(DateTime date) => _weekdayNames[date.weekday - 1];

String monthDay(DateTime date) => '${_monthNames[date.month - 1].substring(0, 3)} ${date.day}';
