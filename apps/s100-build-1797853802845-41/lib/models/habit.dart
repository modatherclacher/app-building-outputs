import 'package:flutter/material.dart';

import '../date_helpers.dart';

class HabitDraft {
  const HabitDraft({
    required this.name,
    required this.emoji,
    required this.accent,
  });

  final String name;
  final String emoji;
  final Color accent;
}

class HabitEmoji {
  const HabitEmoji(this.symbol, this.label);

  final String symbol;
  final String label;
}

class HabitOptions {
  const HabitOptions._();

  static const List<HabitEmoji> emojis = <HabitEmoji>[
    HabitEmoji('💧', 'Water'),
    HabitEmoji('📖', 'Reading'),
    HabitEmoji('🏃', 'Movement'),
    HabitEmoji('🧘', 'Calm'),
    HabitEmoji('🥗', 'Nourishment'),
    HabitEmoji('🌿', 'Outside'),
    HabitEmoji('✍️', 'Writing'),
    HabitEmoji('🛏️', 'Rest'),
  ];

  static const List<Color> accents = <Color>[
    Color(0xFF3F7FA6),
    Color(0xFF3F7A57),
    Color(0xFFB17722),
    Color(0xFFC45C4A),
    Color(0xFF7465BD),
    Color(0xFFA34F7A),
  ];
}

class Habit {
  Habit({
    required this.id,
    required this.name,
    required this.emoji,
    required this.accent,
    required this.createdAt,
    Set<String>? completedDays,
  }) : completedDays = completedDays ?? <String>{};

  final String id;
  final String name;
  final String emoji;
  final Color accent;
  final DateTime createdAt;
  final Set<String> completedDays;

  bool isDone(DateTime day) => completedDays.contains(dayKey(day));

  bool toggle(DateTime day) {
    final key = dayKey(day);
    if (completedDays.add(key)) {
      return true;
    }
    completedDays.remove(key);
    return false;
  }

  int get totalCheckIns => completedDays.length;

  int currentStreak(DateTime today) {
    var cursor = dateOnly(today);
    if (!isDone(cursor)) {
      cursor = addDays(cursor, -1);
    }
    var streak = 0;
    while (isDone(cursor) && streak < 3660) {
      streak += 1;
      cursor = addDays(cursor, -1);
    }
    return streak;
  }

  int get bestStreak {
    if (completedDays.isEmpty) {
      return 0;
    }
    final dates = completedDays.map(DateTime.parse).toList()..sort();
    var best = 0;
    var run = 0;
    DateTime? previous;
    for (final date in dates) {
      if (previous != null && dayKey(addDays(previous, 1)) == dayKey(date)) {
        run += 1;
      } else {
        run = 1;
      }
      if (run > best) {
        best = run;
      }
      previous = date;
    }
    return best;
  }

  int completionsInLastDays(DateTime today, int days) {
    var count = 0;
    for (final day in lastDays(today, days)) {
      if (isDone(day)) {
        count += 1;
      }
    }
    return count;
  }
}
