String formatPrice(num value) {
  final rounded = value.roundToDouble();
  if ((value - rounded).abs() < 0.001) {
    return '${rounded.toInt()} ر.س';
  }
  var text = value.toStringAsFixed(2);
  if (text.endsWith('0')) {
    text = text.substring(0, text.length - 1);
  }
  return '$text ر.س';
}

const List<String> _arabicMonths = [
  'يناير',
  'فبراير',
  'مارس',
  'أبريل',
  'مايو',
  'يونيو',
  'يوليو',
  'أغسطس',
  'سبتمبر',
  'أكتوبر',
  'نوفمبر',
  'ديسمبر',
];

String formatDate(DateTime date) {
  return '${date.day} ${_arabicMonths[date.month - 1]} ${date.year}';
}

String formatTime(DateTime date) {
  final hour = date.hour % 12 == 0 ? 12 : date.hour % 12;
  final minute = date.minute.toString().padLeft(2, '0');
  final period = date.hour >= 12 ? 'م' : 'ص';
  return '$hour:$minute $period';
}

String formatDateTime(DateTime date) {
  return '${formatDate(date)}، ${formatTime(date)}';
}

String formatShortDateTime(DateTime date) {
  return '${date.day}/${date.month}/${date.year} • ${formatTime(date)}';
}

String formatNumber(num value) {
  final text = value.round().toString();
  final buffer = StringBuffer();
  for (var i = 0; i < text.length; i++) {
    if (i > 0 && (text.length - i) % 3 == 0) {
      buffer.write(',');
    }
    buffer.write(text[i]);
  }
  return buffer.toString();
}
