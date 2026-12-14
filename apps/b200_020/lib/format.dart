const List<String> _months = <String>[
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

String formatDate(DateTime dateTime) {
  final int hourOfTwelve = dateTime.hour % 12 == 0 ? 12 : dateTime.hour % 12;
  final String minute = dateTime.minute.toString().padLeft(2, '0');
  final String period = dateTime.hour >= 12 ? 'PM' : 'AM';
  return '${_months[dateTime.month - 1]} ${dateTime.day}, '
      '${dateTime.year} · $hourOfTwelve:$minute $period';
}

String formatWeight(double value) {
  if (value == value.roundToDouble()) {
    return value.toStringAsFixed(0);
  }
  return value.toStringAsFixed(1);
}

String formatNumber(double value) {
  final String raw = formatWeight(value);
  final int dot = raw.indexOf('.');
  final String whole = dot == -1 ? raw : raw.substring(0, dot);
  final String fraction = dot == -1 ? '' : raw.substring(dot);
  final StringBuffer buffer = StringBuffer();
  for (int i = 0; i < whole.length; i++) {
    if (i > 0 && (whole.length - i) % 3 == 0) {
      buffer.write(',');
    }
    buffer.write(whole[i]);
  }
  return '$buffer$fraction';
}
