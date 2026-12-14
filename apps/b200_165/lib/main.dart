import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'workout_log.dart';

void main() {
  runApp(const BoundApp());
}

class BoundApp extends StatelessWidget {
  const BoundApp({super.key});

  static const _seedColor = Color(0xFF2F6B4F);

  static ThemeData _theme(Brightness brightness) {
    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: ColorScheme.fromSeed(
        seedColor: _seedColor,
        brightness: brightness,
      ),
      appBarTheme: const AppBarTheme(centerTitle: false),
    );
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Bound b200_165',
      debugShowCheckedModeBanner: false,
      themeMode: ThemeMode.system,
      theme: _theme(Brightness.light),
      darkTheme: _theme(Brightness.dark),
      home: const WorkoutLogScreen(),
    );
  }
}

class WorkoutLogScreen extends StatefulWidget {
  const WorkoutLogScreen({super.key});

  @override
  State<WorkoutLogScreen> createState() => _WorkoutLogScreenState();
}

class _WorkoutLogScreenState extends State<WorkoutLogScreen> {
  final WorkoutLog _log = WorkoutLog();

  @override
  void dispose() {
    _log.dispose();
    super.dispose();
  }

  Future<void> _addExercise() async {
    final draft = await showDialog<ExerciseDraft>(
      context: context,
      builder: (context) => const _ExerciseDialog(),
    );
    if (!mounted || draft == null) {
      return;
    }
    _log.addExercise(draft);
    _showSnack('${draft.name} added to today\'s workout.');
  }

  Future<void> _editExercise(ExerciseEntry entry) async {
    final draft = await showDialog<ExerciseDraft>(
      context: context,
      builder: (context) => _ExerciseDialog(initial: entry),
    );
    if (!mounted || draft == null) {
      return;
    }
    _log.updateExercise(entry, draft);
    _showSnack('Exercise updated.');
  }

  void _deleteExercise(ExerciseEntry entry) {
    final index = _log.entries.indexOf(entry);
    if (index == -1) {
      return;
    }
    _log.removeExercise(entry);
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: Text('${entry.name} removed.'),
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () => _log.insertExercise(index, entry),
        ),
      ),
    );
  }

  Future<void> _handleMenu(_MenuAction action) async {
    if (action == _MenuAction.resetSets) {
      _log.resetCompletedSets();
      _showSnack('Set progress reset.');
      return;
    }

    final shouldClear = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear workout?'),
        content: const Text(
          'This removes every exercise and resets today\'s session.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Clear'),
          ),
        ],
      ),
    );

    if (!mounted || shouldClear != true) {
      return;
    }
    _log.clear();
    _showSnack('Workout cleared.');
  }

  void _showSnack(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _log,
      builder: (context, _) {
        final entries = _log.entries;
        return Scaffold(
          appBar: AppBar(
            title: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Workout Log',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                ),
                Text(
                  'Bound b200_165',
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        letterSpacing: 0.8,
                        fontWeight: FontWeight.w600,
                      ),
                ),
              ],
            ),
            actions: [
              PopupMenuButton<_MenuAction>(
                tooltip: 'Workout options',
                onSelected: _handleMenu,
                itemBuilder: (context) => [
                  PopupMenuItem(
                    value: _MenuAction.resetSets,
                    enabled: _log.hasCompletedSets,
                    child: const _MenuRow(
                      icon: Icons.restart_alt_rounded,
                      label: 'Reset set progress',
                    ),
                  ),
                  PopupMenuItem(
                    value: _MenuAction.clearWorkout,
                    enabled: entries.isNotEmpty,
                    child: const _MenuRow(
                      icon: Icons.delete_sweep_outlined,
                      label: 'Clear workout',
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 4),
            ],
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: _addExercise,
            icon: const Icon(Icons.add_rounded),
            label: const Text('Log exercise'),
          ),
          body: SafeArea(
            top: false,
            child: Column(
              children: [
                _SummaryBanner(log: _log),
                Expanded(
                  child: entries.isEmpty
                      ? _EmptyState(onAdd: _addExercise)
                      : ListView.separated(
                          padding: const EdgeInsets.fromLTRB(16, 2, 16, 100),
                          itemCount: entries.length,
                          separatorBuilder: (context, index) =>
                              const SizedBox(height: 12),
                          itemBuilder: (context, index) {
                            final entry = entries[index];
                            return _ExerciseCard(
                              key: ValueKey<ExerciseEntry>(entry),
                              entry: entry,
                              index: index,
                              onToggleSet: (setIndex) =>
                                  _log.toggleSet(entry, setIndex),
                              onEdit: () => _editExercise(entry),
                              onDelete: () => _deleteExercise(entry),
                            );
                          },
                        ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _SummaryBanner extends StatelessWidget {
  const _SummaryBanner({required this.log});

  final WorkoutLog log;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final progress = log.progress;

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 14),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: scheme.primaryContainer,
        borderRadius: BorderRadius.circular(26),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.calendar_today_rounded,
                size: 15,
                color: scheme.onPrimaryContainer.withValues(alpha: 0.8),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  _formatSessionDate(DateTime.now()).toUpperCase(),
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: scheme.onPrimaryContainer.withValues(alpha: 0.8),
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.1,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Today\'s workout',
            style: theme.textTheme.headlineSmall?.copyWith(
              color: scheme.onPrimaryContainer,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.4,
            ),
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: _Stat(
                  label: 'Exercises',
                  value: '${log.entries.length}',
                  color: scheme.onPrimaryContainer,
                ),
              ),
              Expanded(
                child: _Stat(
                  label: 'Sets',
                  value: '${log.completedSets}/${log.totalSets}',
                  color: scheme.onPrimaryContainer,
                ),
              ),
              Expanded(
                child: _Stat(
                  label: 'Reps',
                  value: '${log.completedReps}/${log.totalReps}',
                  color: scheme.onPrimaryContainer,
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: Text(
                  log.totalReps == 0
                      ? 'Add an exercise to start logging.'
                      : '${log.completedReps} of ${log.totalReps} reps complete',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onPrimaryContainer.withValues(alpha: 0.85),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Text(
                '${(progress * 100).round()}%',
                style: theme.textTheme.labelLarge?.copyWith(
                  color: scheme.onPrimaryContainer,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(99),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 8,
              color: scheme.primary,
              backgroundColor:
                  scheme.onPrimaryContainer.withValues(alpha: 0.16),
            ),
          ),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value, required this.color});

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(
            value,
            style: textTheme.titleLarge?.copyWith(
              color: color,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.3,
            ),
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label.toUpperCase(),
          style: textTheme.labelSmall?.copyWith(
            color: color.withValues(alpha: 0.72),
            fontWeight: FontWeight.w700,
            letterSpacing: 1,
          ),
        ),
      ],
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.onAdd});

  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(32, 16, 32, 96),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 84,
              height: 84,
              decoration: BoxDecoration(
                color: scheme.secondaryContainer,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.fitness_center_rounded,
                size: 38,
                color: scheme.onSecondaryContainer,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'No exercises yet',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Log an exercise, choose your sets and reps, then tick off each '
              'set as you finish it.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: scheme.onSurfaceVariant,
                height: 1.45,
              ),
            ),
            const SizedBox(height: 20),
            FilledButton.tonalIcon(
              onPressed: onAdd,
              icon: const Icon(Icons.add_rounded),
              label: const Text('Add first exercise'),
            ),
          ],
        ),
      ),
    );
  }
}

class _ExerciseCard extends StatelessWidget {
  const _ExerciseCard({
    super.key,
    required this.entry,
    required this.index,
    required this.onToggleSet,
    required this.onEdit,
    required this.onDelete,
  });

  final ExerciseEntry entry;
  final int index;
  final ValueChanged<int> onToggleSet;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final complete = entry.isComplete;

    return Card(
      margin: EdgeInsets.zero,
      elevation: 0,
      color: scheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(22),
        side: BorderSide(
          color: complete
              ? scheme.primary.withValues(alpha: 0.55)
              : scheme.outlineVariant.withValues(alpha: 0.65),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 8, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 42,
                  height: 42,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: complete
                        ? scheme.primary
                        : scheme.secondaryContainer,
                    shape: BoxShape.circle,
                  ),
                  child: complete
                      ? Icon(
                          Icons.check_rounded,
                          color: scheme.onPrimary,
                          size: 23,
                        )
                      : Text(
                          '${index + 1}',
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: scheme.onSecondaryContainer,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        entry.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${entry.sets} sets \u00d7 ${entry.reps} reps',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                PopupMenuButton<_ExerciseAction>(
                  tooltip: 'Exercise actions',
                  icon: const Icon(Icons.more_vert_rounded),
                  onSelected: (action) {
                    if (action == _ExerciseAction.edit) {
                      onEdit();
                    } else {
                      onDelete();
                    }
                  },
                  itemBuilder: (context) => [
                    const PopupMenuItem(
                      value: _ExerciseAction.edit,
                      child: _MenuRow(
                        icon: Icons.edit_outlined,
                        label: 'Edit',
                      ),
                    ),
                    PopupMenuItem(
                      value: _ExerciseAction.delete,
                      child: _MenuRow(
                        icon: Icons.delete_outline_rounded,
                        label: 'Delete',
                        color: scheme.error,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 14),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (var setIndex = 0;
                    setIndex < entry.completedSets.length;
                    setIndex++)
                  _SetChip(
                    label: 'Set ${setIndex + 1}',
                    done: entry.completedSets[setIndex],
                    onTap: () => onToggleSet(setIndex),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: Text(
                    '${entry.completedSetCount} of ${entry.sets} sets logged',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ),
                Text(
                  '${entry.completedSetCount * entry.reps} reps',
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: complete ? scheme.primary : scheme.onSurfaceVariant,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(width: 8),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _SetChip extends StatelessWidget {
  const _SetChip({
    required this.label,
    required this.done,
    required this.onTap,
  });

  final String label;
  final bool done;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Semantics(
      button: true,
      selected: done,
      child: Material(
        color: done ? scheme.primary : scheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(20),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  done
                      ? Icons.check_circle_rounded
                      : Icons.radio_button_unchecked_rounded,
                  size: 16,
                  color: done ? scheme.onPrimary : scheme.onSurfaceVariant,
                ),
                const SizedBox(width: 5),
                Text(
                  label,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: done ? scheme.onPrimary : scheme.onSurfaceVariant,
                    fontWeight: done ? FontWeight.w800 : FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ExerciseDialog extends StatefulWidget {
  const _ExerciseDialog({this.initial});

  final ExerciseEntry? initial;

  @override
  State<_ExerciseDialog> createState() => _ExerciseDialogState();
}

class _ExerciseDialogState extends State<_ExerciseDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _setsController;
  late final TextEditingController _repsController;

  @override
  void initState() {
    super.initState();
    final initial = widget.initial;
    _nameController = TextEditingController(text: initial?.name ?? '');
    _setsController = TextEditingController(text: '${initial?.sets ?? 3}');
    _repsController = TextEditingController(text: '${initial?.reps ?? 10}');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _setsController.dispose();
    _repsController.dispose();
    super.dispose();
  }

  String? _validateName(String? value) {
    final name = value?.trim() ?? '';
    if (name.isEmpty) {
      return 'Name is required';
    }
    if (name.length > 40) {
      return 'Use 40 characters or fewer';
    }
    return null;
  }

  String? _validateSets(String? value) {
    final sets = int.tryParse(value ?? '');
    if (sets == null) {
      return 'Required';
    }
    if (sets < 1 || sets > 20) {
      return 'Enter 1-20';
    }
    return null;
  }

  String? _validateReps(String? value) {
    final reps = int.tryParse(value ?? '');
    if (reps == null) {
      return 'Required';
    }
    if (reps < 1 || reps > 100) {
      return 'Enter 1-100';
    }
    return null;
  }

  void _submit() {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }
    Navigator.of(context).pop(
      ExerciseDraft(
        name: _nameController.text.trim(),
        sets: int.parse(_setsController.text),
        reps: int.parse(_repsController.text),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final editing = widget.initial != null;
    final theme = Theme.of(context);

    return AlertDialog(
      scrollable: true,
      title: Text(editing ? 'Edit exercise' : 'Log exercise'),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextFormField(
              controller: _nameController,
              autofocus: true,
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(
                labelText: 'Exercise name',
                hintText: 'e.g. Bench press',
                prefixIcon: Icon(Icons.fitness_center_rounded),
                border: OutlineInputBorder(),
              ),
              validator: _validateName,
            ),
            const SizedBox(height: 16),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _setsController,
                    keyboardType: TextInputType.number,
                    textInputAction: TextInputAction.next,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                    ],
                    decoration: const InputDecoration(
                      labelText: 'Sets',
                      helperText: '1-20',
                      border: OutlineInputBorder(),
                    ),
                    validator: _validateSets,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: _repsController,
                    keyboardType: TextInputType.number,
                    textInputAction: TextInputAction.done,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                    ],
                    decoration: const InputDecoration(
                      labelText: 'Reps',
                      helperText: '1-100',
                      border: OutlineInputBorder(),
                    ),
                    validator: _validateReps,
                    onFieldSubmitted: (_) => _submit(),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              'Tick off each set on the workout card as you complete it.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
                height: 1.4,
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _submit,
          child: Text(editing ? 'Save changes' : 'Add exercise'),
        ),
      ],
    );
  }
}

class _MenuRow extends StatelessWidget {
  const _MenuRow({required this.icon, required this.label, this.color});

  final IconData icon;
  final String label;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 20, color: color),
        const SizedBox(width: 12),
        Text(label, style: color == null ? null : TextStyle(color: color)),
      ],
    );
  }
}

enum _MenuAction { resetSets, clearWorkout }

enum _ExerciseAction { edit, delete }

const _weekdays = [
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
  'Sunday',
];

const _months = [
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

String _formatSessionDate(DateTime date) {
  return '${_weekdays[date.weekday - 1]}, ${_months[date.month - 1]} ${date.day}';
}
