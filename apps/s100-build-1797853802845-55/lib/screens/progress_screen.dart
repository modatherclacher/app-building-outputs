import 'package:flutter/material.dart';

import '../theme.dart';
import '../widgets/add_habit_sheet.dart';
import '../widgets/empty_state.dart';
import '../widgets/habit_scope.dart';
import '../widgets/stat_card.dart';
import '../widgets/week_chart.dart';

class ProgressScreen extends StatelessWidget {
  const ProgressScreen({super.key});

  String _todayMessage(int completed, int total, bool allDone) {
    if (allDone) return 'Every habit checked off. Nice work.';
    if (completed == 0) return 'Nothing checked off yet. Start with one.';
    return 'Keep going. Each check adds up.';
  }

  @override
  Widget build(BuildContext context) {
    final store = HabitScope.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    if (store.isEmpty) {
      return EmptyState(
        icon: Icons.insights_outlined,
        title: 'No progress yet',
        message:
            'Add your first habit and your weekly progress will appear here.',
        actionLabel: 'Add a habit',
        onAction: () => showAddHabitSheet(context),
      );
    }

    final completed = store.completedToday;
    final total = store.totalToday;
    final progress = store.todayProgress;
    final allDone = store.allDoneToday;
    final appColors = AppColors.of(context);
    final bestStreak = store.bestCurrentStreak;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
      children: [
        Text(
          'Your rhythm',
          style: theme.textTheme.headlineSmall
              ?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 4),
        Text(
          'A calm look at how your habits are going.',
          style: theme.textTheme.bodyMedium
              ?.copyWith(color: scheme.onSurfaceVariant),
        ),
        const SizedBox(height: 20),
        WeekChart(days: store.lastSevenDays()),
        const SizedBox(height: 16),
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: StatCard(
                  icon: Icons.local_fire_department_outlined,
                  label: 'Best streak',
                  value: bestStreak == 1 ? '1 day' : '$bestStreak days',
                  caption: 'Current run',
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: StatCard(
                  icon: Icons.task_alt,
                  label: 'Total check-ins',
                  value: '${store.totalCheckIns}',
                  caption: 'All time',
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Card(
          margin: EdgeInsets.zero,
          elevation: 0,
          color: scheme.surfaceContainerHigh,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.today_outlined, color: scheme.primary),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Today so far',
                        style: theme.textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.w700),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '$completed of $total',
                      style: theme.textTheme.labelLarge
                          ?.copyWith(color: scheme.primary),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: progress,
                    minHeight: 12,
                    backgroundColor: scheme.surfaceContainerHighest,
                    color: allDone ? appColors.success : scheme.primary,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  _todayMessage(completed, total, allDone),
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color:
                        allDone ? appColors.success : scheme.onSurfaceVariant,
                    fontWeight: allDone ? FontWeight.w600 : FontWeight.w400,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 24),
        SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            onPressed: () => showAddHabitSheet(context),
            icon: const Icon(Icons.add),
            label: const Text('Add habit'),
          ),
        ),
      ],
    );
  }
}
