import 'package:flutter/material.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';
import '../widgets/add_habit_sheet.dart';
import '../widgets/empty_state.dart';
import '../widgets/habit_tile.dart';

const List<String> _weekdays = <String>[
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
  'Sunday',
];

const List<String> _months = <String>[
  'January',
  'February',
  'March',
  'April',
  'May',
  'June',
  'July',
  'August',
  'September',
  'October',
  'November',
  'December',
];

String formatLongDate(DateTime date) {
  final String weekday = _weekdays[date.weekday - 1];
  final String month = _months[date.month - 1];
  return '$weekday, $month ${date.day}';
}

class TodayScreen extends StatelessWidget {
  const TodayScreen({super.key, required this.store});

  final HabitStore store;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;

    return AnimatedBuilder(
      animation: store,
      builder: (BuildContext context, Widget? _) {
        final DateTime today = store.today;
        final int total = store.habitCount;
        final int done = store.todayDone;
        final double progress = store.todayCompletion;
        final bool allDone = total > 0 && done == total;

        return Scaffold(
          appBar: AppBar(
            title: const Text('Today'),
            actions: <Widget>[
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: IconButton.filledTonal(
                  tooltip: 'Add habit',
                  onPressed: () => showAddHabitSheet(context, store),
                  icon: const Icon(Icons.add_rounded),
                ),
              ),
            ],
          ),
          body: SafeArea(
            top: false,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
              children: <Widget>[
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Text(
                    formatLongDate(today),
                    style: theme.textTheme.titleMedium
                        ?.copyWith(color: scheme.onSurfaceVariant),
                  ),
                ),
                const SizedBox(height: 16),
                _TodayProgressCard(
                  progress: progress,
                  done: done,
                  total: total,
                  allDone: allDone,
                ),
                const SizedBox(height: 24),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Row(
                    children: <Widget>[
                      Expanded(
                        child: Text(
                          'Daily checklist',
                          style: theme.textTheme.titleLarge
                              ?.copyWith(fontWeight: FontWeight.w700),
                        ),
                      ),
                      if (total > 0)
                        Text(
                          '$done of $total done',
                          style: theme.textTheme.labelLarge
                              ?.copyWith(color: scheme.onSurfaceVariant),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                if (total == 0)
                  EmptyState(
                    icon: Icons.playlist_add_check_circle_outlined,
                    title: 'No habits yet',
                    message:
                        'Add your first habit and it will show up here as a daily checklist.',
                    actionLabel: 'Add a habit',
                    onAction: () => showAddHabitSheet(context, store),
                  )
                else
                  for (final Habit habit in store.habits)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: HabitCheckTile(
                        habit: habit,
                        date: today,
                        onToggle: () => store.toggleHabit(habit.id, today),
                      ),
                    ),
                if (allDone) ...<Widget>[
                  const SizedBox(height: 4),
                  _AllDoneBanner(count: total),
                ],
                const SizedBox(height: 20),
                FilledButton.icon(
                  onPressed: () => showAddHabitSheet(context, store),
                  icon: const Icon(Icons.add_rounded),
                  label: const Text('Add habit'),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _TodayProgressCard extends StatelessWidget {
  const _TodayProgressCard({
    required this.progress,
    required this.done,
    required this.total,
    required this.allDone,
  });

  final double progress;
  final int done;
  final int total;
  final bool allDone;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final int percent = (progress * 100).round();

    final String headline;
    if (total == 0) {
      headline = 'A fresh start';
    } else if (allDone) {
      headline = 'All done for today';
    } else if (done == 0) {
      headline = 'Ready when you are';
    } else {
      headline = 'Keep the streak going';
    }

    return Card(
      color: scheme.surfaceContainerLow,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                SizedBox(
                  width: 72,
                  height: 72,
                  child: Stack(
                    alignment: Alignment.center,
                    children: <Widget>[
                      SizedBox(
                        width: 72,
                        height: 72,
                        child: CircularProgressIndicator(
                          value: progress,
                          strokeWidth: 8,
                          strokeCap: StrokeCap.round,
                          backgroundColor: scheme.surfaceContainerHighest,
                          color: allDone ? scheme.tertiary : scheme.primary,
                        ),
                      ),
                      Text(
                        '$percent%',
                        style: theme.textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.w700),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        headline,
                        style: theme.textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        total == 0
                            ? 'Add a habit to build your daily checklist.'
                            : '$done of $total habits complete today',
                        style: theme.textTheme.bodyMedium
                            ?.copyWith(color: scheme.onSurfaceVariant),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 8,
                backgroundColor: scheme.surfaceContainerHighest,
                color: allDone ? scheme.tertiary : scheme.primary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AllDoneBanner extends StatelessWidget {
  const _AllDoneBanner({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: scheme.tertiaryContainer,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: <Widget>[
          Icon(Icons.celebration_rounded, color: scheme.onTertiaryContainer),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              count == 1
                  ? 'Checklist complete. See you tomorrow.'
                  : 'All $count habits checked off. See you tomorrow.',
              style: theme.textTheme.bodyLarge?.copyWith(
                color: scheme.onTertiaryContainer,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
