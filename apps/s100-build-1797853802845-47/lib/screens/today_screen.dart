import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../app_theme.dart';
import '../habit_tracker.dart';
import '../widgets/empty_state.dart';
import '../widgets/habit_editor_sheet.dart';
import '../widgets/habit_tile.dart';
import '../widgets/progress_ring.dart';

class TodayScreen extends StatelessWidget {
  const TodayScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final tracker = HabitScope.of(context);
    final habits = tracker.habits;
    final now = DateTime.now();

    final children = <Widget>[
      _DateHeading(now: now),
      const SizedBox(height: 20),
      _TodaySummary(tracker: tracker),
      const SizedBox(height: 28),
      if (habits.isEmpty) ...[
        Row(
          children: [
            Expanded(
              child: Text(
                "Today's checklist",
                style: theme.textTheme.titleLarge,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        EmptyState(
          icon: Icons.playlist_add_check_circle_outlined,
          title: 'Start with one small habit',
          message:
              'Choose a tiny action you can repeat each day. It will appear on this checklist.',
          actionLabel: 'Create a habit',
          onAction: () => openHabitEditor(context),
        ),
      ] else ...[
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: Text(
                "Today's checklist",
                style: theme.textTheme.titleLarge,
              ),
            ),
            const SizedBox(width: 8),
            Text(
              '${tracker.completedToday}/${habits.length}',
              style: theme.textTheme.labelLarge?.copyWith(
                color: scheme.primary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        for (var index = 0; index < habits.length; index++) ...[
          Builder(
            builder: (context) {
              final habit = habits[index];
              final completed = tracker.isCompleted(habit);
              return HabitTile(
                habit: habit,
                completed: completed,
                streak: tracker.habitStreak(habit),
                onTap: () {
                  HapticFeedback.selectionClick();
                  tracker.toggleHabit(habit.id);
                },
                trailing: CompletionMark(completed: completed),
              );
            },
          ),
          if (index != habits.length - 1) const SizedBox(height: 12),
        ],
        if (tracker.allDoneToday) ...[
          const SizedBox(height: 16),
          const _AllDoneBanner(),
        ],
        const SizedBox(height: 24),
        SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            onPressed: () => openHabitEditor(context),
            icon: const Icon(Icons.add_rounded),
            label: const Text('Add a habit'),
          ),
        ),
      ],
      const SizedBox(height: 28),
    ];

    return CustomScrollView(
      slivers: [
        SliverAppBar.large(
          title: const Text('Today'),
          actions: [
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: IconButton.filledTonal(
                onPressed: () => openHabitEditor(context),
                tooltip: 'Add habit',
                icon: const Icon(Icons.add_rounded),
              ),
            ),
          ],
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 0),
          sliver: SliverList(
            delegate: SliverChildListDelegate(children),
          ),
        ),
      ],
    );
  }
}

class _DateHeading extends StatelessWidget {
  const _DateHeading({required this.now});

  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          _formattedDate(now).toUpperCase(),
          style: theme.textTheme.labelLarge?.copyWith(
            color: scheme.primary,
            letterSpacing: 0.9,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          '${_greeting(now)}. Ready for a calmer day?',
          style: theme.textTheme.headlineMedium,
        ),
        const SizedBox(height: 8),
        Text(
          'A short checklist is enough. Check in, breathe, and keep going.',
          style: theme.textTheme.bodyLarge?.copyWith(
            color: scheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

class _TodaySummary extends StatelessWidget {
  const _TodaySummary({required this.tracker});

  final HabitTracker tracker;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final total = tracker.habits.length;
    final done = tracker.completedToday;
    final allDone = tracker.allDoneToday;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        children: [
          ProgressRing(
            progress: tracker.todayProgress,
            size: 96,
            strokeWidth: 10,
            center: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '${(tracker.todayProgress * 100).round()}%',
                  style: theme.textTheme.titleLarge,
                ),
                Text(
                  'done',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: scheme.onSurfaceVariant,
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
                Text(
                  allDone
                      ? 'All done for today'
                      : total == 0
                          ? 'A fresh start'
                          : '$done of $total complete',
                  style: theme.textTheme.titleLarge,
                ),
                const SizedBox(height: 6),
                Text(
                  allDone
                      ? 'Take a breath. You showed up today.'
                      : 'One check at a time. Keep it gentle.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _InfoPill(
                      icon: Icons.local_fire_department_rounded,
                      label: tracker.currentStreak == 0
                          ? 'Start a streak'
                          : '${tracker.currentStreak} day streak',
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoPill extends StatelessWidget {
  const _InfoPill({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 17, color: scheme.primary),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.labelMedium?.copyWith(
                color: scheme.onSurfaceVariant,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AllDoneBanner extends StatelessWidget {
  const _AllDoneBanner();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final success = AppTheme.success(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.successContainer(context),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          Icon(Icons.verified_rounded, color: success),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'Every habit is checked off. Enjoy the rest of your day.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: scheme.onSurface,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

String _formattedDate(DateTime date) {
  const weekdays = [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];
  const months = [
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
  return '${weekdays[date.weekday - 1]}, ${months[date.month - 1]} ${date.day}';
}

String _greeting(DateTime date) {
  if (date.hour < 12) {
    return 'Good morning';
  }
  if (date.hour < 17) {
    return 'Good afternoon';
  }
  return 'Good evening';
}
