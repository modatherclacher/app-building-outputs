import 'package:flutter/material.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';

const List<String> _weekdayNames = <String>[
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
  'Sunday',
];

const List<String> _weekdayShort = <String>[
  'M',
  'T',
  'W',
  'T',
  'F',
  'S',
  'S',
];

const List<String> _monthNames = <String>[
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

const List<String> _emojiChoices = <String>[
  '💧',
  '📚',
  '🏃',
  '🧘',
  '🥗',
  '😴',
  '✍️',
  '🎯',
  '💪',
  '🎨',
  '🎸',
  '🌱',
  '🧹',
  '💰',
  '☀️',
  '🦷',
  '📵',
  '✅',
];

class HabitHome extends StatefulWidget {
  const HabitHome({super.key});

  @override
  State<HabitHome> createState() => _HabitHomeState();
}

class _HabitHomeState extends State<HabitHome> {
  final HabitStore _store = HabitStore();
  final DateTime _today = DateUtils.dateOnly(DateTime.now());
  late DateTime _selectedDay;

  @override
  void initState() {
    super.initState();
    _selectedDay = _today;
  }

  @override
  void dispose() {
    _store.dispose();
    super.dispose();
  }

  void _selectDay(DateTime day) {
    setState(() => _selectedDay = DateUtils.dateOnly(day));
  }

  void _shiftDay(int days) {
    _selectDay(_selectedDay.add(Duration(days: days)));
  }

  Future<void> _openAddHabit() async {
    final result = await showModalBottomSheet<({String name, String emoji})>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) => const _AddHabitSheet(),
    );
    if (result == null || !mounted) return;
    _store.addHabit(name: result.name, emoji: result.emoji);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text('"${result.name}" added to your checklist')),
      );
  }

  Future<void> _confirmDelete(Habit habit) async {
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete habit?'),
        content: Text('Remove "${habit.name}" and all of its check-ins?'),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (shouldDelete == true) {
      _store.removeHabit(habit);
    }
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Bound Habits'),
        actions: <Widget>[
          IconButton(
            tooltip: 'Jump to today',
            onPressed:
                DateUtils.isSameDay(_selectedDay, _today)
                    ? null
                    : () => _selectDay(_today),
            icon: const Icon(Icons.today_outlined),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openAddHabit,
        icon: const Icon(Icons.add),
        label: const Text('New habit'),
      ),
      body: ListenableBuilder(
        listenable: _store,
        builder: (context, child) {
          final List<Habit> habits = _store.habits;
          final int completed = _store.completedCountOn(_selectedDay);
          final int total = habits.length;
          final double ratio = total == 0 ? 0 : completed / total;
          return SafeArea(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 104),
              children: <Widget>[
                _buildHeader(scheme, completed, total, ratio),
                const SizedBox(height: 16),
                _buildWeekStrip(scheme, habits),
                const SizedBox(height: 24),
                _buildChecklistHeader(scheme, completed, total),
                const SizedBox(height: 12),
                if (habits.isEmpty)
                  _buildEmptyState(scheme)
                else
                  for (final Habit habit in habits) ...<Widget>[
                    _HabitTile(
                      habit: habit,
                      day: _selectedDay,
                      onToggle: () =>
                          _store.toggleCompletion(habit, _selectedDay),
                      onDelete: () => _confirmDelete(habit),
                    ),
                    const SizedBox(height: 10),
                  ],
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildHeader(
    ColorScheme scheme,
    int completed,
    int total,
    double ratio,
  ) {
    final String message;
    if (total == 0) {
      message = 'Add a habit to get started.';
    } else if (completed == 0) {
      message = 'A fresh day — check off your first habit.';
    } else if (completed == total) {
      message = 'All done for the day! 🎉';
    } else {
      message = 'Keep it going — ${total - completed} left.';
    }

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        gradient: LinearGradient(
          colors: <Color>[scheme.primaryContainer, scheme.tertiaryContainer],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  _relativeLabel(_selectedDay),
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    color: scheme.onPrimaryContainer,
                    letterSpacing: 0.6,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _longDate(_selectedDay),
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: scheme.onPrimaryContainer,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  message,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: scheme.onPrimaryContainer,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          _ProgressRing(value: ratio, completed: completed, total: total),
        ],
      ),
    );
  }

  Widget _buildWeekStrip(ColorScheme scheme, List<Habit> habits) {
    final DateTime weekStart = _selectedDay.subtract(
      Duration(days: _selectedDay.weekday - 1),
    );
    final List<DateTime> days = List<DateTime>.generate(
      7,
      (int index) => weekStart.add(Duration(days: index)),
    );
    return Row(
      children: <Widget>[
        _WeekArrow(icon: Icons.chevron_left, onPressed: () => _shiftDay(-7)),
        const SizedBox(width: 4),
        for (final DateTime day in days)
          Expanded(
            child: _DayCell(
              day: day,
              selected: DateUtils.isSameDay(day, _selectedDay),
              isToday: DateUtils.isSameDay(day, _today),
              hasProgress: habits.any((Habit habit) => habit.isCompletedOn(day)),
              onTap: () => _selectDay(day),
            ),
          ),
        const SizedBox(width: 4),
        _WeekArrow(icon: Icons.chevron_right, onPressed: () => _shiftDay(7)),
      ],
    );
  }

  Widget _buildChecklistHeader(ColorScheme scheme, int completed, int total) {
    return Row(
      children: <Widget>[
        Text(
          'Daily checklist',
          style: Theme.of(
            context,
          ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
        ),
        const Spacer(),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: scheme.secondaryContainer,
            borderRadius: BorderRadius.circular(999),
          ),
          child: Text(
            '$completed of $total done',
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
              color: scheme.onSecondaryContainer,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildEmptyState(ColorScheme scheme) {
    return Card(
      elevation: 0,
      color: scheme.surfaceContainerHighest.withValues(alpha: 0.5),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
        child: Column(
          children: <Widget>[
            const Text('🌱', style: TextStyle(fontSize: 44)),
            const SizedBox(height: 12),
            Text(
              'No habits yet',
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 6),
            Text(
              'Add your first habit and start building a streak.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: _openAddHabit,
              icon: const Icon(Icons.add),
              label: const Text('Add habit'),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProgressRing extends StatelessWidget {
  const _ProgressRing({
    required this.value,
    required this.completed,
    required this.total,
  });

  final double value;
  final int completed;
  final int total;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return SizedBox(
      width: 88,
      height: 88,
      child: Stack(
        alignment: Alignment.center,
        children: <Widget>[
          SizedBox(
            width: 88,
            height: 88,
            child: CircularProgressIndicator(
              value: value,
              strokeWidth: 8,
              strokeCap: StrokeCap.round,
              backgroundColor: scheme.surface.withValues(alpha: 0.45),
              valueColor: AlwaysStoppedAnimation<Color>(scheme.primary),
            ),
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Text(
                '$completed/$total',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: scheme.onPrimaryContainer,
                ),
              ),
              Text(
                'done',
                style: TextStyle(
                  fontSize: 11,
                  color: scheme.onPrimaryContainer.withValues(alpha: 0.8),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _WeekArrow extends StatelessWidget {
  const _WeekArrow({required this.icon, required this.onPressed});

  final IconData icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: onPressed,
      child: SizedBox(
        width: 26,
        height: 44,
        child: Icon(icon, size: 20, color: scheme.onSurfaceVariant),
      ),
    );
  }
}

class _DayCell extends StatelessWidget {
  const _DayCell({
    required this.day,
    required this.selected,
    required this.isToday,
    required this.hasProgress,
    required this.onTap,
  });

  final DateTime day;
  final bool selected;
  final bool isToday;
  final bool hasProgress;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 1),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOut,
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: selected ? scheme.primary : Colors.transparent,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color:
                  selected
                      ? scheme.primary
                      : isToday
                      ? scheme.primary.withValues(alpha: 0.6)
                      : Colors.transparent,
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Text(
                _weekdayShort[day.weekday - 1],
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                  color:
                      selected
                          ? scheme.onPrimary.withValues(alpha: 0.8)
                          : scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                '${day.day}',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: selected ? scheme.onPrimary : scheme.onSurface,
                ),
              ),
              const SizedBox(height: 4),
              Container(
                width: 4,
                height: 4,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color:
                      hasProgress
                          ? (selected ? scheme.onPrimary : scheme.primary)
                          : Colors.transparent,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HabitTile extends StatelessWidget {
  const _HabitTile({
    required this.habit,
    required this.day,
    required this.onToggle,
    required this.onDelete,
  });

  final Habit habit;
  final DateTime day;
  final VoidCallback onToggle;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final bool done = habit.isCompletedOn(day);
    final int streak = habit.streak(day);
    final String subtitle;
    if (done) {
      subtitle =
          streak > 1 ? 'Completed · 🔥 $streak day streak' : 'Completed today';
    } else {
      subtitle = streak > 0 ? '🔥 $streak day streak' : 'Tap to check off';
    }

    return Card(
      elevation: 0,
      margin: EdgeInsets.zero,
      color:
          done
              ? habit.color.withValues(alpha: 0.10)
              : scheme.surfaceContainerHighest.withValues(alpha: 0.45),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(
          color:
              done ? habit.color.withValues(alpha: 0.45) : Colors.transparent,
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onToggle,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 12, 6, 12),
          child: Row(
            children: <Widget>[
              Container(
                width: 46,
                height: 46,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: habit.color.withValues(alpha: 0.16),
                  shape: BoxShape.circle,
                ),
                child: Text(habit.emoji, style: const TextStyle(fontSize: 23)),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      habit.name,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                        decoration: done ? TextDecoration.lineThrough : null,
                        color:
                            done ? scheme.onSurfaceVariant : scheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      subtitle,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: done ? habit.color : Colors.transparent,
                  border: Border.all(
                    color: done ? habit.color : scheme.outlineVariant,
                    width: 2,
                  ),
                ),
                child:
                    done
                        ? const Icon(
                          Icons.check_rounded,
                          size: 21,
                          color: Colors.white,
                        )
                        : null,
              ),
              PopupMenuButton<String>(
                tooltip: 'Habit options',
                icon: Icon(Icons.more_vert, color: scheme.onSurfaceVariant),
                onSelected: (String value) {
                  if (value == 'delete') {
                    onDelete();
                  }
                },
                itemBuilder: (BuildContext context) => const <PopupMenuEntry<String>>[
                  PopupMenuItem<String>(
                    value: 'delete',
                    child: Row(
                      children: <Widget>[
                        Icon(Icons.delete_outline),
                        SizedBox(width: 8),
                        Text('Delete'),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AddHabitSheet extends StatefulWidget {
  const _AddHabitSheet();

  @override
  State<_AddHabitSheet> createState() => _AddHabitSheetState();
}

class _AddHabitSheetState extends State<_AddHabitSheet> {
  final TextEditingController _controller = TextEditingController();
  String _emoji = '✅';
  bool _showError = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final String name = _controller.text.trim();
    if (name.isEmpty) {
      setState(() => _showError = true);
      return;
    }
    Navigator.of(context).pop((name: name, emoji: _emoji));
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                'New habit',
                style: Theme.of(
                  context,
                ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 4),
              Text(
                'Pick an emoji and give it a short name.',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _controller,
                autofocus: true,
                textCapitalization: TextCapitalization.sentences,
                textInputAction: TextInputAction.done,
                onSubmitted: (_) => _submit(),
                decoration: InputDecoration(
                  labelText: 'Habit name',
                  hintText: 'e.g. Stretch for 5 minutes',
                  errorText: _showError ? 'Enter a name for your habit' : null,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text('Emoji', style: Theme.of(context).textTheme.labelLarge),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: <Widget>[
                  for (final String emoji in _emojiChoices)
                    InkWell(
                      borderRadius: BorderRadius.circular(12),
                      onTap: () => setState(() => _emoji = emoji),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 150),
                        width: 42,
                        height: 42,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color:
                              _emoji == emoji
                                  ? scheme.primaryContainer
                                  : scheme.surfaceContainerHighest.withValues(
                                    alpha: 0.6,
                                  ),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color:
                                _emoji == emoji
                                    ? scheme.primary
                                    : Colors.transparent,
                            width: 2,
                          ),
                        ),
                        child: Text(emoji, style: const TextStyle(fontSize: 21)),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _submit,
                  child: const Padding(
                    padding: EdgeInsets.symmetric(vertical: 4),
                    child: Text('Add habit'),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

String _relativeLabel(DateTime day) {
  final DateTime today = DateUtils.dateOnly(DateTime.now());
  final int difference = day.difference(today).inDays;
  if (difference == 0) return 'TODAY';
  if (difference == -1) return 'YESTERDAY';
  if (difference == 1) return 'TOMORROW';
  return _weekdayNames[day.weekday - 1].toUpperCase();
}

String _longDate(DateTime day) {
  return '${_weekdayNames[day.weekday - 1]}, '
      '${_monthNames[day.month - 1]} ${day.day}';
}
