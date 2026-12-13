import 'package:flutter/material.dart';

void main() {
  runApp(const StressStress045App());
}

/// Root widget: Material 3, follows the system light/dark setting.
class StressStress045App extends StatelessWidget {
  const StressStress045App({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Stress stress045',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(useMaterial3: true),
      darkTheme: ThemeData(useMaterial3: true, brightness: Brightness.dark),
      themeMode: ThemeMode.system,
      home: const WorkoutLogPage(),
    );
  }
}

/// A single set: the target reps and whether it has been completed.
class ExerciseSet {
  ExerciseSet({required this.reps, this.done = false});

  int reps;
  bool done;
}

/// An exercise made up of a list of sets.
class Exercise {
  Exercise({
    required this.name,
    required int setCount,
    required int repsPerSet,
  }) : sets = List.generate(setCount, (_) => ExerciseSet(reps: repsPerSet));

  final String name;
  final List<ExerciseSet> sets;

  int get completedSets => sets.where((s) => s.done).length;
}

/// In-memory state for the whole workout log.
class WorkoutLog extends ChangeNotifier {
  WorkoutLog() {
    _exercises.addAll([
      Exercise(name: 'Bench Press', setCount: 3, repsPerSet: 10),
      Exercise(name: 'Squat', setCount: 3, repsPerSet: 8),
      Exercise(name: 'Pull-up', setCount: 3, repsPerSet: 6),
    ]);
  }

  final List<Exercise> _exercises = [];

  List<Exercise> get exercises => List.unmodifiable(_exercises);

  int get totalSets => _exercises.fold(0, (sum, e) => sum + e.sets.length);

  int get completedSets => _exercises.fold(0, (sum, e) => sum + e.completedSets);

  void addExercise(String name, int setCount, int repsPerSet) {
    _exercises.add(
      Exercise(name: name.trim(), setCount: setCount, repsPerSet: repsPerSet),
    );
    notifyListeners();
  }

  void toggleSet(int exerciseIndex, int setIndex) {
    final set = _exercises[exerciseIndex].sets[setIndex];
    set.done = !set.done;
    notifyListeners();
  }

  void removeExercise(int exerciseIndex) {
    _exercises.removeAt(exerciseIndex);
    notifyListeners();
  }

  void resetProgress() {
    for (final exercise in _exercises) {
      for (final set in exercise.sets) {
        set.done = false;
      }
    }
    notifyListeners();
  }
}

class WorkoutLogPage extends StatefulWidget {
  const WorkoutLogPage({super.key});

  @override
  State<WorkoutLogPage> createState() => _WorkoutLogPageState();
}

class _WorkoutLogPageState extends State<WorkoutLogPage> {
  final WorkoutLog _log = WorkoutLog();

  void _openAddSheet() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => AddExerciseSheet(onAdd: _log.addExercise),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Workout Log')),
      floatingActionButton: FloatingActionButton(
        onPressed: _openAddSheet,
        child: const Icon(Icons.add),
      ),
      body: ListenableBuilder(
        listenable: _log,
        builder: (context, _) {
          final exercises = _log.exercises;
          if (exercises.isEmpty) {
            return const _EmptyLog();
          }
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
            children: [
              _ProgressHeader(log: _log),
              for (var i = 0; i < exercises.length; i++)
                _ExerciseCard(
                  exercise: exercises[i],
                  onToggleSet: (setIndex) => _log.toggleSet(i, setIndex),
                  onRemove: () => _log.removeExercise(i),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _ProgressHeader extends StatelessWidget {
  const _ProgressHeader({required this.log});

  final WorkoutLog log;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final total = log.totalSets;
    final done = log.completedSets;
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    '$done of $total sets done',
                    style: theme.textTheme.titleMedium,
                  ),
                ),
                if (done > 0)
                  IconButton(
                    tooltip: 'Reset progress',
                    onPressed: log.resetProgress,
                    icon: const Icon(Icons.restart_alt),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            LinearProgressIndicator(
              value: total == 0 ? 0 : done / total,
              minHeight: 8,
              borderRadius: BorderRadius.circular(4),
            ),
          ],
        ),
      ),
    );
  }
}

class _ExerciseCard extends StatelessWidget {
  const _ExerciseCard({
    required this.exercise,
    required this.onToggleSet,
    required this.onRemove,
  });

  final Exercise exercise;
  final void Function(int setIndex) onToggleSet;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(exercise.name, style: theme.textTheme.titleLarge),
                ),
                IconButton(
                  tooltip: 'Remove exercise',
                  onPressed: onRemove,
                  icon: const Icon(Icons.delete_outline),
                ),
              ],
            ),
            Text(
              '${exercise.sets.length} sets × ${exercise.sets.first.reps} reps',
              style: theme.textTheme.bodyMedium
                  ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (var i = 0; i < exercise.sets.length; i++)
                  FilterChip(
                    selected: exercise.sets[i].done,
                    onSelected: (_) => onToggleSet(i),
                    label: Text('Set ${i + 1} · ${exercise.sets[i].reps} reps'),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyLog extends StatelessWidget {
  const _EmptyLog();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.fitness_center,
              size: 64, color: theme.colorScheme.outline),
          const SizedBox(height: 12),
          Text('No exercises yet', style: theme.textTheme.titleMedium),
          const SizedBox(height: 4),
          Text(
            'Tap + to log your first set.',
            style: theme.textTheme.bodyMedium,
          ),
        ],
      ),
    );
  }
}

class AddExerciseSheet extends StatefulWidget {
  const AddExerciseSheet({super.key, required this.onAdd});

  final void Function(String name, int setCount, int repsPerSet) onAdd;

  @override
  State<AddExerciseSheet> createState() => _AddExerciseSheetState();
}

class _AddExerciseSheetState extends State<AddExerciseSheet> {
  final _nameController = TextEditingController();

  int _setCount = 3;
  int _repsPerSet = 10;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _submit() {
    final name = _nameController.text.trim();
    if (name.isEmpty) return;
    widget.onAdd(name, _setCount, _repsPerSet);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        16,
        16,
        16,
        16 + MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('New exercise',
              style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 16),
          TextField(
            controller: _nameController,
            autofocus: true,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(
              labelText: 'Exercise name',
              border: OutlineInputBorder(),
            ),
            onSubmitted: (_) => _submit(),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _Stepper(
                  label: 'Sets',
                  value: _setCount,
                  min: 1,
                  max: 20,
                  onChanged: (v) => setState(() => _setCount = v),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _Stepper(
                  label: 'Reps / set',
                  value: _repsPerSet,
                  min: 1,
                  max: 100,
                  onChanged: (v) => setState(() => _repsPerSet = v),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: _submit,
            icon: const Icon(Icons.fitness_center),
            label: const Text('Add exercise'),
          ),
        ],
      ),
    );
  }
}

class _Stepper extends StatelessWidget {
  const _Stepper({
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
  });

  final String label;
  final int value;
  final int min;
  final int max;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: Theme.of(context).textTheme.labelLarge),
        const SizedBox(height: 4),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            IconButton.filledTonal(
              onPressed: value > min ? () => onChanged(value - 1) : null,
              icon: const Icon(Icons.remove),
            ),
            Text('$value', style: Theme.of(context).textTheme.titleLarge),
            IconButton.filledTonal(
              onPressed: value < max ? () => onChanged(value + 1) : null,
              icon: const Icon(Icons.add),
            ),
          ],
        ),
      ],
    );
  }
}
