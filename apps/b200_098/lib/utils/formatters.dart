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

String formatMoney(double amount) => '\$${amount.toStringAsFixed(2)}';

String formatExpenseDate(DateTime date) {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final day = DateTime(date.year, date.month, date.day);
  final difference = today.difference(day).inDays;

  if (difference == 0) {
    return 'Today';
  }
  if (difference == 1) {
    return 'Yesterday';
  }
  return '${_months[date.month - 1]} ${date.day}';
}

String formatFullDate(DateTime date) =>
    '${_months[date.month - 1]} ${date.day}, ${date.year}';
