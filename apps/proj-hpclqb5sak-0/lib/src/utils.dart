import 'package:flutter/material.dart';

const String appName = 'Pocket Toolkit';
const String appVersion = '1.0.0';

void showAppSnackBar(
  BuildContext context,
  String message, {
  SnackBarAction? action,
}) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message), action: action));
}

String twoDigits(int value) => value.toString().padLeft(2, '0');

String formatClock(DateTime time) =>
    '${twoDigits(time.hour)}:${twoDigits(time.minute)}';

String formatNoteDate(DateTime date) {
  final now = DateTime.now();
  final sameDay =
      now.year == date.year && now.month == date.month && now.day == date.day;
  if (sameDay) {
    return 'Today, ${formatClock(date)}';
  }
  final yesterday =
      DateTime(now.year, now.month, now.day).subtract(const Duration(days: 1));
  final isYesterday = yesterday.year == date.year &&
      yesterday.month == date.month &&
      yesterday.day == date.day;
  if (isYesterday) {
    return 'Yesterday, ${formatClock(date)}';
  }
  const months = [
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
  return '${months[date.month - 1]} ${date.day}, ${date.year}';
}
