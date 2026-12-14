const List<String> _months = [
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

String formatCurrency(double value) {
  final isNegative = value < 0;
  final parts = value.abs().toStringAsFixed(2).split('.');
  final whole = parts.first;
  final buffer = StringBuffer();
  for (var i = 0; i < whole.length; i++) {
    if (i > 0 && (whole.length - i) % 3 == 0) {
      buffer.write(',');
    }
    buffer.write(whole[i]);
  }
  return '${isNegative ? '-' : ''}\$${buffer.toString()}.${parts.last}';
}

String formatDate(DateTime date, {DateTime? relativeTo}) {
  final now = relativeTo ?? DateTime.now();
  final month = _months[date.month - 1];
  if (date.year == now.year) {
    return '$month ${date.day}';
  }
  return '$month ${date.day}, ${date.year}';
}
