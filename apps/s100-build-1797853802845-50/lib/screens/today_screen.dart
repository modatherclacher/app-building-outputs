import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../state/habit_scope.dart';
import '../state/habit_store.dart';
import '../theme.dart';
import '../utils/date_format.dart';
import '../widgets/add_habit_sheet.dart';
import '../widgets/empty_state.dart';
import '../widgets/habit_tile.dart';
import '../widgets/primary_action_bar.dart';

class TodayScreen extends StatelessWidget {
  const TodayScreen({super.key});

  Future<void> _addHabit(BuildContext context) async {
    final added = await showAddHabitSheet(context);
    if (added != null && context.mounted) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text('Added "$added" to your checklist.')),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final store = HabitScope.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final habits = store.habits;
    final allDone = store.allDoneToday;

    return Column(
      children: [
        Expanded(
          child: CustomScrollView(
            slivers: [
              const SliverAppBar.large(title: Text('Today')),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                sliver: SliverList.list(
                  children: [
                    Text(
                      formatLongDate(DateTime.now()),
                      style: theme.textTheme.bodyLarge?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 16),
                    _TodaySummary(store: store),
                    const SizedBox(height: 20),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Daily checklist',
                            style: theme.textTheme.titleLarge,
                          ),
                        ),
                        if (habits.isNotEmpty)
                          IconButton(
                            tooltip: allDone
                                ? 'All habits are done'
                                : 'Mark all as done',
                            onPressed: allDone
                                ? null
                                : () {
                                    HapticFeedback.mediumImpact();
                                    store.completeAllToday();
                                  },
                            icon: const Icon(Icons.done_all_rounded),
                          ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    if (habits.isEmpty)
                      const EmptyState(
                        icon: Icons.checklist_rounded,
                        title: 'A calm place to start',
                        message:
                            'Add your first habit and check it off each day. Small steps count.',
                      )
                    else
                      for (final habit in habits) HabitTile(habit: habit),
                  ],
                ),
              ),
            ],
          ),
        ),
        PrimaryActionBar(
          label: habits.isEmpty ? 'Add your first habit' : 'Add a habit',
          icon: Icons.add_rounded,
          onPressed: () => _addHabit(context),
        ),
      ],
    );
  }
}

class _TodaySummary extends StatelessWidget {
  const _TodaySummary({required this.store});

  final HabitStore store;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final colors = context.appColors;
    final progress = store.todayProgress;
    final complete = store.allDoneToday;
    final accent = complete ? colors.success : scheme.primary;

    final String headline;
    final String detail;
    if (store.totalToday == 0) {
      headline = 'A fresh start';
      detail = 'Your checklist is empty. Add a habit to begin.';
    } else if (complete) {
      headline = 'All done for today';
      detail =
          '${store.doneToday} of ${store.totalToday} habits complete. Enjoy the rest of your day.';
    } else {
      headline = 'Keep going, gently';
      detail =
          '${store.doneToday} of ${store.totalToday} habits complete today.';
    }

    return Card(
      color: scheme.surfaceContainerHigh,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            SizedBox(
              width: 78,
              height: 78,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  SizedBox.expand(
                    child: CircularProgressIndicator(
                      value: progress,
                      strokeWidth: 8,
                      strokeCap: StrokeCap.round,
                      backgroundColor: scheme.surfaceContainerHighest,
                      valueColor: AlwaysStoppedAnimation<Color>(accent),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(14),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        '${(progress * 100).round()}%',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 20),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(headline, style: theme.textTheme.titleMedium),
                  const SizedBox(height: 6),
                  Text(
                    detail,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
