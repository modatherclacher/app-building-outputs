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

String money(double value) => '\$${value.toStringAsFixed(2)}';

String shortDate(DateTime date) => '${_months[date.month - 1]} ${date.day}';
