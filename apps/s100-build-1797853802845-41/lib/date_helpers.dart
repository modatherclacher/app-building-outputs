DateTime dateOnly(DateTime date) => DateTime(date.year, date.month, date.day);

DateTime addDays(DateTime date, int days) =>
    DateTime(date.year, date.month, date.day + days);

String dayKey(DateTime date) {
  final year = date.year.toString().padLeft(4, '0');
  final month = date.month.toString().padLeft(2, '0');
  final day = date.day.toString().padLeft(2, '0');
  return '$year-$month-$day';
}

String weekdayLetter(DateTime date) {
  const letters = <String>['M', 'T', 'W', 'T', 'F', 'S', 'S'];
  return letters[date.weekday - 1];
}

List<DateTime> lastDays(DateTime end, int count) {
  final last = dateOnly(end);
  return List<DateTime>.generate(
    count,
    (index) => addDays(last, index - (count - 1)),
  );
}
