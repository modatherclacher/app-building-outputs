import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'workout_log.dart';

void main() {
  runApp(const WorkoutApp());
}

class WorkoutApp extends StatelessWidget {
  const WorkoutApp({super.key, this.log});

  final WorkoutLog? log;

  @override
  Widget build(BuildContext context) {
    const seedColor = Color(0xFF4F46E5);
    return MaterialApp(
      title: 'Workout Log',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: seedColor,
        brightness: Brightness.light,
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: seedColor,
        brightness: Brightness.dark,
      ),
      themeMode: ThemeMode.system,
      home: WorkoutHome(initialLog: log),
    );
  }
}

class WorkoutHome extends StatefulWidget {
  const WorkoutHome({super.key, this.initialLog});

  final WorkoutLog? initialLog;

  @override
  State<WorkoutHome> createState() => _WorkoutHomeState();
}

class _WorkoutHomeState extends State<WorkoutHome> {
  late final WorkoutLog _log;
  late final bool _ownsLog;

  @override
  void initState() {
    super.initState();
    _ownsLog = widget.initialLog == null;
    _log = widget.initialLog ?? WorkoutLog();
  }

  @override
  void dispose() {
    if (_ownsLog) _log.dispose();
    super.dispose();
  }

  Future<void> _addExercise() async {
    final name = await showDialog<String>(
      context: context,
      builder: (_) => const _ExerciseDialog(),
    );
    if (name != null) _log.addExercise(name);
  }

  Future<void> _addSet(ExerciseLog exercise) async {
    final entry = await showDialog<SetEntry>(
      context: context,
      builder: (_) => _SetDialog(exercise: exercise),
    );
    if (entry != null) {
      _log.addSet(exercise.id, entry.reps, entry.weight);
    }
  }

  void _confirmClear() {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear workout?'),
        content: const Text('This removes every exercise and set.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              _log.clearAll();
              Navigator.pop(context);
            },
            child: const Text('Clear'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Workout Log'),
        actions: [
          IconButton(
            tooltip: 'Clear workout',
            onPressed: _log.exerciseCount == 0 ? null : _confirmClear,
            icon: const Icon(Icons.delete_sweep_outlined),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addExercise,
        icon: const Icon(Icons.add),
        label: const Text('Exercise'),
      ),
      body: ListenableBuilder(
        listenable: _log,
        builder: (context, _) {
          if (_log.exerciseCount == 0) {
            return _EmptyState(
              onAdd: _addExercise,
              color: scheme.primary,
            );
          }
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
            children: [
              _SummaryCard(log: _log),
              const SizedBox(height: 20),
              Padding(
                padding: const EdgeInsets.only(left: 4, bottom: 8),
                child: Text(
                  'Exercises',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              for (final exercise in _log.exercises)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _ExerciseCard(
                    exercise: exercise,
                    onAddSet: () => _addSet(exercise),
                    onRemoveSet: (index) =>
                        _log.removeSetAt(exercise.id, index),
                    onDelete: () => _log.removeExercise(exercise.id),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({required this.log});

  final WorkoutLog log;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 12),
      decoration: BoxDecoration(
        color: scheme.primaryContainer,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        children: [
          _Stat(value: '${log.exerciseCount}', label: 'Exercises', color: scheme),
          _divider(scheme),
          _Stat(value: '${log.totalSets}', label: 'Sets', color: scheme),
          _divider(scheme),
          _Stat(value: '${log.totalReps}', label: 'Reps', color: scheme),
        ],
      ),
    );
  }

  Widget _divider(ColorScheme scheme) => Container(
        width: 1,
        height: 36,
        color: scheme.onPrimaryContainer.withValues(alpha: 0.2),
      );
}

class _Stat extends StatelessWidget {
  const _Stat({required this.value, required this.label, required this.color});

  final String value;
  final String label;
  final ColorScheme color;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Text(
            value,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: color.onPrimaryContainer,
                ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: color.onPrimaryContainer.withValues(alpha: 0.8),
                ),
          ),
        ],
      ),
    );
  }
}

class _ExerciseCard extends StatelessWidget {
  const _ExerciseCard({
    required this.exercise,
    required this.onAddSet,
    required this.onRemoveSet,
    required this.onDelete,
  });

  final ExerciseLog exercise;
  final VoidCallback onAddSet;
  final ValueChanged<int> onRemoveSet;
  final VoidCallback onDelete;

  String _setLabel(SetEntry set) {
    if (set.weight <= 0) return '${set.reps} reps';
    final weight = set.weight == set.weight.roundToDouble()
        ? set.weight.toInt().toString()
        : set.weight.toStringAsFixed(1);
    return '${set.reps} × ${weight}kg';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final summary = [
      '${exercise.sets.length} ${exercise.sets.length == 1 ? 'set' : 'sets'}',
      '${exercise.totalReps} reps',
      if (exercise.volume > 0)
        '${exercise.volume.toStringAsFixed(0)} kg volume',
    ].join(' · ');

    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 12, 8, 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: scheme.secondaryContainer,
                  foregroundColor: scheme.onSecondaryContainer,
                  child: Text('${exercise.sets.length}'),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        exercise.name,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        summary,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Delete exercise',
                  onPressed: onDelete,
                  icon: const Icon(Icons.delete_outline),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                for (var i = 0; i < exercise.sets.length; i++)
                  InputChip(
                    avatar: CircleAvatar(
                      backgroundColor: scheme.secondaryContainer,
                      foregroundColor: scheme.onSecondaryContainer,
                      child: Text('${i + 1}'),
                    ),
                    label: Text(_setLabel(exercise.sets[i])),
                    onDeleted: () => onRemoveSet(i),
                    deleteIcon: const Icon(Icons.close, size: 18),
                  ),
                ActionChip(
                  onPressed: onAddSet,
                  avatar: const Icon(Icons.add, size: 18),
                  label: const Text('Set'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.onAdd, required this.color});

  final VoidCallback onAdd;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.fitness_center, size: 72, color: color),
            const SizedBox(height: 16),
            Text(
              'No exercises yet',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Text(
              'Add your first exercise, then log reps for each set.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: onAdd,
              icon: const Icon(Icons.add),
              label: const Text('Add exercise'),
            ),
          ],
        ),
      ),
    );
  }
}

class _ExerciseDialog extends StatefulWidget {
  const _ExerciseDialog();

  @override
  State<_ExerciseDialog> createState() => _ExerciseDialogState();
}

class _ExerciseDialogState extends State<_ExerciseDialog> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final name = _controller.text.trim();
    if (name.isEmpty) return;
    Navigator.pop(context, name);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('New exercise'),
      content: TextField(
        controller: _controller,
        autofocus: true,
        textCapitalization: TextCapitalization.words,
        textInputAction: TextInputAction.done,
        onSubmitted: (_) => _submit(),
        decoration: const InputDecoration(
          labelText: 'Exercise name',
          hintText: 'e.g. Deadlift',
          border: OutlineInputBorder(),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(onPressed: _submit, child: const Text('Add')),
      ],
    );
  }
}

class _SetDialog extends StatefulWidget {
  const _SetDialog({required this.exercise});

  final ExerciseLog exercise;

  @override
  State<_SetDialog> createState() => _SetDialogState();
}

class _SetDialogState extends State<_SetDialog> {
  late final TextEditingController _reps;
  late final TextEditingController _weight;

  @override
  void initState() {
    super.initState();
    final last = widget.exercise.sets.isEmpty
        ? null
        : widget.exercise.sets.last;
    _reps = TextEditingController(text: last == null ? '8' : '${last.reps}');
    _weight = TextEditingController(
      text: last == null ? '0' : _formatWeight(last.weight),
    );
  }

  String _formatWeight(double value) => value == value.roundToDouble()
      ? value.toInt().toString()
      : value.toStringAsFixed(1);

  @override
  void dispose() {
    _reps.dispose();
    _weight.dispose();
    super.dispose();
  }

  void _submit() {
    final reps = int.tryParse(_reps.text.trim());
    if (reps == null || reps <= 0) return;
    final weight = double.tryParse(_weight.text.trim()) ?? 0;
    Navigator.pop(
      context,
      SetEntry(reps: reps, weight: weight.isFinite && weight > 0 ? weight : 0),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('Add set — ${widget.exercise.name}'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _reps,
            autofocus: true,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            decoration: const InputDecoration(
              labelText: 'Reps',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _weight,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(
              labelText: 'Weight in kg (optional)',
              border: OutlineInputBorder(),
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(onPressed: _submit, child: const Text('Add set')),
      ],
    );
  }
}
