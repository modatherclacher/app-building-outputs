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

/// Formats a value as US dollars with two decimals, e.g. `$42.30`.
String formatMoney(double value) => '\$${value.toStringAsFixed(2)}';

/// Formats a full date, e.g. `Mar 4, 2026`.
String formatFullDate(DateTime date) =>
    '${_months[date.month - 1]} ${date.day}, ${date.year}';

/// Friendly relative date for list rows: Today, Yesterday, `N days ago`, or a
/// full date for older / future entries.
String formatRelativeDate(DateTime date) {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final target = DateTime(date.year, date.month, date.day);
  final difference = today.difference(target).inDays;
  if (difference == 0) return 'Today';
  if (difference == 1) return 'Yesterday';
  if (difference > 1 && difference < 7) return '$difference days ago';
  return formatFullDate(date);
}
