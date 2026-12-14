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

String formatDate(DateTime date) {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final day = DateTime(date.year, date.month, date.day);
  final difference = today.difference(day).inDays;

  final time =
      '${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';

  if (difference == 0) {
    return 'Today, $time';
  }
  if (difference == 1) {
    return 'Yesterday, $time';
  }
  return '${date.day} ${_months[date.month - 1]} ${date.year}';
}

String formatWeight(double weight) {
  if (weight == weight.roundToDouble()) {
    return weight.toStringAsFixed(0);
  }
  return weight.toStringAsFixed(1);
}

String formatVolume(double volume) {
  if (volume >= 1000) {
    return '${(volume / 1000).toStringAsFixed(1)}k kg';
  }
  return '${volume.toStringAsFixed(0)} kg';
}
