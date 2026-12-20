const List<String> _weekdayNames = <String>[
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
  'Sunday',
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

const List<String> _shortMonthNames = <String>[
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

DateTime dateOnly(DateTime date) => DateTime(date.year, date.month, date.day);

DateTime addDays(DateTime date, int days) =>
    DateTime(date.year, date.month, date.day + days);

String dateKey(DateTime date) {
  final year = date.year.toString().padLeft(4, '0');
  final month = date.month.toString().padLeft(2, '0');
  final day = date.day.toString().padLeft(2, '0');
  return '$year-$month-$day';
}

bool isSameDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

int dayDifference(DateTime from, DateTime to) {
  final start = DateTime.utc(from.year, from.month, from.day);
  final end = DateTime.utc(to.year, to.month, to.day);
  return end.difference(start).inDays;
}

String weekdayName(DateTime date) => _weekdayNames[date.weekday - 1];

String weekdayInitial(DateTime date) => weekdayName(date).substring(0, 1);

String monthName(DateTime date) => _monthNames[date.month - 1];

String shortMonthName(DateTime date) => _shortMonthNames[date.month - 1];

String monthYearLabel(DateTime date) => '${monthName(date)} ${date.year}';

String fullDateLabel(DateTime date) =>
    '${weekdayName(date)}, ${monthName(date)} ${date.day}';

String shortDateLabel(DateTime date) => '${shortMonthName(date)} ${date.day}';

String dateRangeLabel(DateTime start, DateTime end) {
  if (start.month == end.month && start.year == end.year) {
    return '${shortMonthName(start)} ${start.day} to ${end.day}';
  }
  return '${shortDateLabel(start)} to ${shortDateLabel(end)}';
}

String streakLabel(int days) => '$days ${days == 1 ? 'day' : 'days'}';

String habitCountLabel(int count) =>
    '$count ${count == 1 ? 'habit' : 'habits'}';
