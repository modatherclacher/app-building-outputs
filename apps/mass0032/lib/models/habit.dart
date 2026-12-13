import 'package:flutter/foundation.dart' show immutable;

String dateKey(DateTime day) =>
    '${day.year.toString().padLeft(4, '0')}-'
    '${day.month.toString().padLeft(2, '0')}-'
    '${day.day.toString().padLeft(2, '0')}';

@immutable
class Habit {
  const Habit({
    required this.id,
    required this.name,
    this.emoji = '✅',
    Set<String>? completedDates,
  }) : _completedDates = completedDates ?? const {};

  final String id;
  final String name;
  final String emoji;
  final Set<String> _completedDates;

  bool isDoneOn(DateTime day) => _completedDates.contains(dateKey(day));

  int get streak {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    var cursor = _completedDates.contains(dateKey(today))
        ? today
        : DateTime(now.year, now.month, now.day - 1);
    var count = 0;
    while (_completedDates.contains(dateKey(cursor))) {
      count++;
      cursor = DateTime(cursor.year, cursor.month, cursor.day - 1);
    }
    return count;
  }

  Habit toggleOn(DateTime day) {
    final next = Set<String>.from(_completedDates);
    if (!next.remove(dateKey(day))) next.add(dateKey(day));
    return Habit(
      id: id,
      name: name,
      emoji: emoji,
      completedDates: next,
    );
  }
}
