class Habit {
  Habit({
    required this.id,
    required this.name,
    required this.emoji,
    Set<DateTime>? completions,
  }) : completions = completions ?? <DateTime>{};

  final String id;
  final String name;
  final String emoji;
  final Set<DateTime> completions;

  static DateTime dayOf(DateTime value) =>
      DateTime(value.year, value.month, value.day);

  bool isDoneOn(DateTime day) => completions.contains(dayOf(day));

  void toggle(DateTime day) {
    final normalized = dayOf(day);
    if (!completions.remove(normalized)) {
      completions.add(normalized);
    }
  }

  void markDone(DateTime day) {
    completions.add(dayOf(day));
  }

  int streak(DateTime today) {
    var day = dayOf(today);
    if (!isDoneOn(day)) {
      day = dayOf(DateTime(day.year, day.month, day.day - 1));
      if (!isDoneOn(day)) {
        return 0;
      }
    }

    var count = 0;
    while (isDoneOn(day)) {
      count += 1;
      day = dayOf(DateTime(day.year, day.month, day.day - 1));
    }
    return count;
  }
}
