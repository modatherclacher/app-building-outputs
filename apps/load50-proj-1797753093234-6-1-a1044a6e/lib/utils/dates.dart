DateTime dateOnly(DateTime date) => DateTime(date.year, date.month, date.day);

DateTime addDays(DateTime date, int days) =>
    DateTime(date.year, date.month, date.day + days);

String dateKey(DateTime date) {
  final day = dateOnly(date);
  return '${day.year.toString().padLeft(4, '0')}-'
      '${day.month.toString().padLeft(2, '0')}-'
      '${day.day.toString().padLeft(2, '0')}';
}

const List<String> weekdayShortNames = [
  'Mon',
  'Tue',
  'Wed',
  'Thu',
  'Fri',
  'Sat',
  'Sun',
];

const List<String> weekdayInitials = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

const List<String> weekdayFullNames = [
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

const List<String> monthFullNames = [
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

String weekdayShortName(DateTime date) => weekdayShortNames[date.weekday - 1];

String weekdayFullName(DateTime date) => weekdayFullNames[date.weekday - 1];

String weekdayInitial(DateTime date) => weekdayInitials[date.weekday - 1];

String shortDateLabel(DateTime date) =>
    '${monthShortNames[date.month - 1]} ${date.day}';

String longDateLabel(DateTime date) =>
    '${weekdayFullName(date)}, ${monthFullNames[date.month - 1]} ${date.day}';
