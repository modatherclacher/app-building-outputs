DateTime dateOnly(DateTime value) =>
    DateTime(value.year, value.month, value.day);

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

const List<String> weekdayInitials = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

String weekdayInitial(DateTime date) =>
    weekdayInitials[(date.weekday - 1) % 7];

String formatFullDate(DateTime date) =>
    '${_weekdayNames[date.weekday - 1]}, ${_monthNames[date.month - 1]} ${date.day}';

List<DateTime> lastSevenDays([DateTime? now]) {
  final today = dateOnly(now ?? DateTime.now());
  return [for (var i = 6; i >= 0; i--) today.subtract(Duration(days: i))];
}
