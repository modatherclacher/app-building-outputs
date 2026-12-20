const List<String> weekdayShortNames = [
  'Mon',
  'Tue',
  'Wed',
  'Thu',
  'Fri',
  'Sat',
  'Sun',
];

const List<String> weekdayLongNames = [
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
  'Sunday',
];

const List<String> monthShortNames = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec',
];

const List<String> monthLongNames = [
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

DateTime dateOnly(DateTime date) => DateTime(date.year, date.month, date.day);

DateTime addDays(DateTime date, int days) =>
    DateTime(date.year, date.month, date.day + days);

bool isSameDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

String dateKey(DateTime date) {
  final month = date.month.toString().padLeft(2, '0');
  final day = date.day.toString().padLeft(2, '0');
  return '${date.year}-$month-$day';
}

String weekdayShort(DateTime date) => weekdayShortNames[date.weekday - 1];

String weekdayLong(DateTime date) => weekdayLongNames[date.weekday - 1];

String monthShort(DateTime date) => monthShortNames[date.month - 1];

String monthLong(DateTime date) => monthLongNames[date.month - 1];

String weekdayNarrow(DateTime date) => weekdayShort(date).substring(0, 1);

/// Example: "Sat 20 Dec".
String shortDate(DateTime date) =>
    '${weekdayShort(date)} ${date.day} ${monthShort(date)}';

/// Example: "Saturday 20 December".
String longDate(DateTime date) =>
    '${weekdayLong(date)} ${date.day} ${monthLong(date)}';

/// Example: "Today, Sat 20 Dec", "Yesterday, Fri 19 Dec" or "Thu 18 Dec".
String relativeDateLabel(DateTime date, DateTime today) {
  if (isSameDay(date, today)) {
    return 'Today, ${shortDate(date)}';
  }
  if (isSameDay(date, addDays(today, -1))) {
    return 'Yesterday, ${shortDate(date)}';
  }
  return shortDate(date);
}

/// Example: "14 to 20 December" or "29 November to 5 December".
String dateRangeLabel(DateTime start, DateTime end) {
  if (start.month == end.month && start.year == end.year) {
    return '${start.day} to ${end.day} ${monthLong(end)}';
  }
  if (start.year == end.year) {
    return '${start.day} ${monthShort(start)} to ${end.day} ${monthShort(end)}';
  }
  return '${start.day} ${monthShort(start)} ${start.year} to '
      '${end.day} ${monthShort(end)} ${end.year}';
}
