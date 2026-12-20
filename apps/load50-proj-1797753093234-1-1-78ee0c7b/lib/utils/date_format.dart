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

String friendlyDate(DateTime date) =>
    '${_weekdayNames[date.weekday - 1]}, ${_monthNames[date.month - 1]} ${date.day}';

String weekdayInitial(DateTime date) => _weekdayNames[date.weekday - 1].substring(0, 1);

String shortDate(DateTime date) =>
    '${_monthNames[date.month - 1].substring(0, 3)} ${date.day}';
