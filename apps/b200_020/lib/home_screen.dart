import 'package:flutter/material.dart';

import 'format.dart';
import 'history_detail_screen.dart';
import 'models.dart';
import 'session_summary_card.dart';
import 'workout_store.dart';

enum _SessionAction { finish, discard }

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.store});

  final WorkoutStore store;

  Future<void> _confirmFinish(BuildContext context) async {
    final WorkoutSession? session = store.active;
    if (session == null) {
      return;
    }
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('Finish workout?'),
          content: Text(
            '${session.completedSets} of ${session.totalSets} sets are complete. '
            'Save this session to your history?',
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Keep training'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Finish'),
            ),
          ],
        );
      },
    );
    if (confirmed == true) {
      store.finishWorkout();
    }
  }

  Future<void> _confirmDiscard(BuildContext context) async {
    if (store.active == null) {
      return;
    }
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('Discard workout?'),
          content: const Text(
            'The exercises and sets in this session will be lost.',
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Discard'),
            ),
          ],
        );
      },
    );
    if (confirmed == true) {
      store.discardWorkout();
    }
  }

  Future<void> _showAddExercise(BuildContext context) async {
    final String? name = await showDialog<String>(
      context: context,
      builder: (BuildContext dialogContext) =>
          const _AddExerciseDialog(),
    );
    if (name != null) {
      store.addExercise(name);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (BuildContext context, Widget? child) {
        final WorkoutSession? active = store.active;
        return Scaffold(
          appBar: AppBar(
            title: const Text('Rep Log'),
            actions: <Widget>[
              if (active != null)
                PopupMenuButton<_SessionAction>(
                  tooltip: 'Workout options',
                  onSelected: (_SessionAction value) {
                    switch (value) {
                      case _SessionAction.finish:
                        _confirmFinish(context);
                      case _SessionAction.discard:
                        _confirmDiscard(context);
                    }
                  },
                  itemBuilder: (BuildContext context) =>
                      <PopupMenuEntry<_SessionAction>>[
                    const PopupMenuItem<_SessionAction>(
                      value: _SessionAction.finish,
                      child: Row(
                        children: <Widget>[
                          Icon(Icons.check_circle_outline),
                          SizedBox(width: 12),
                          Text('Finish workout'),
                        ],
                      ),
                    ),
                    const PopupMenuItem<_SessionAction>(
                      value: _SessionAction.discard,
                      child: Row(
                        children: <Widget>[
                          Icon(Icons.delete_outline),
                          SizedBox(width: 12),
                          Text('Discard workout'),
                        ],
                      ),
                    ),
                  ],
                ),
            ],
          ),
          body: active != null
              ? _ActiveWorkout(store: store, session: active)
              : _HistoryView(store: store),
          floatingActionButton: active != null
              ? FloatingActionButton.extended(
                  onPressed: () => _showAddExercise(context),
                  icon: const Icon(Icons.add),
                  label: const Text('Exercise'),
                )
              : null,
        );
      },
    );
  }
}

class _ActiveWorkout extends StatelessWidget {
  const _ActiveWorkout({required this.store, required this.session});

  final WorkoutStore store;
  final WorkoutSession session;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
      children: <Widget>[
        SessionSummaryCard(session: session),
        const SizedBox(height: 16),
        Row(
          children: <Widget>[
            Text(
              'Exercises',
              style: theme.textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
            const Spacer(),
            Text(
              'Tap a set to edit',
              style: theme.textTheme.labelSmall
                  ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
          ],
        ),
        const SizedBox(height: 8),
        if (session.exercises.isEmpty)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: <Widget>[
                  Icon(
                    Icons.add_circle_outline,
                    size: 32,
                    color: theme.colorScheme.primary,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'No exercises yet',
                    style: theme.textTheme.titleSmall,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Tap the Exercise button to add your first lift.',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          )
        else
          for (final ExerciseLog exercise in session.exercises)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: ExerciseCard(store: store, exercise: exercise),
            ),
      ],
    );
  }
}

class ExerciseCard extends StatelessWidget {
  const ExerciseCard({
    super.key,
    required this.store,
    required this.exercise,
  });

  final WorkoutStore store;
  final ExerciseLog exercise;

  Future<void> _addSet(BuildContext context) async {
    final WorkoutSet? last =
        exercise.sets.isEmpty ? null : exercise.sets.last;
    final _SetResult? result = await showDialog<_SetResult>(
      context: context,
      builder: (BuildContext dialogContext) => _EditSetDialog(
        title: 'Add set',
        initialWeight: last?.weight ?? 20,
        initialReps: last?.reps ?? 10,
      ),
    );
    if (result != null &&
        !result.delete &&
        result.weight != null &&
        result.reps != null) {
      store.addSet(
        exercise.id,
        weight: result.weight!,
        reps: result.reps!,
      );
    }
  }

  Future<void> _editSet(BuildContext context, WorkoutSet set) async {
    final _SetResult? result = await showDialog<_SetResult>(
      context: context,
      builder: (BuildContext dialogContext) => _EditSetDialog(
        title: 'Edit set',
        initialWeight: set.weight,
        initialReps: set.reps,
        allowDelete: true,
      ),
    );
    if (result == null) {
      return;
    }
    if (result.delete) {
      store.removeSet(exercise.id, set.id);
    } else if (result.weight != null && result.reps != null) {
      store.updateSet(
        exercise.id,
        set.id,
        weight: result.weight!,
        reps: result.reps!,
      );
    }
  }

  Future<void> _removeExercise(BuildContext context) async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('Remove exercise?'),
          content: Text(
            '"${exercise.name}" and its sets will be removed from this workout.',
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Remove'),
            ),
          ],
        );
      },
    );
    if (confirmed == true) {
      store.removeExercise(exercise.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 8, 8, 4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                Expanded(
                  child: Text(
                    exercise.name,
                    style: theme.textTheme.titleMedium
                        ?.copyWith(fontWeight: FontWeight.w600),
                  ),
                ),
                Text(
                  '${exercise.completedSets}/${exercise.sets.length} sets',
                  style: theme.textTheme.labelMedium
                      ?.copyWith(color: colors.onSurfaceVariant),
                ),
                PopupMenuButton<String>(
                  tooltip: 'Exercise options',
                  onSelected: (String value) {
                    if (value == 'remove') {
                      _removeExercise(context);
                    }
                  },
                  itemBuilder: (BuildContext context) =>
                      const <PopupMenuEntry<String>>[
                    PopupMenuItem<String>(
                      value: 'remove',
                      child: Row(
                        children: <Widget>[
                          Icon(Icons.delete_outline),
                          SizedBox(width: 12),
                          Text('Remove exercise'),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
            if (exercise.sets.isNotEmpty) const Divider(height: 1),
            for (int i = 0; i < exercise.sets.length; i++)
              _SetRow(
                index: i,
                set: exercise.sets[i],
                onTap: () => _editSet(context, exercise.sets[i]),
                onToggle: () =>
                    store.toggleSet(exercise.id, exercise.sets[i].id),
              ),
            if (exercise.sets.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Text(
                  'No sets yet. Add your first set below.',
                  style: theme.textTheme.bodySmall
                      ?.copyWith(color: colors.onSurfaceVariant),
                ),
              ),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: () => _addSet(context),
                icon: const Icon(Icons.add, size: 18),
                label: const Text('Add set'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SetRow extends StatelessWidget {
  const _SetRow({
    required this.index,
    required this.set,
    required this.onTap,
    required this.onToggle,
  });

  final int index;
  final WorkoutSet set;
  final VoidCallback onTap;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 4),
        child: Row(
          children: <Widget>[
            SizedBox(
              width: 52,
              child: Text(
                'Set ${index + 1}',
                style: theme.textTheme.bodySmall
                    ?.copyWith(color: colors.onSurfaceVariant),
              ),
            ),
            Expanded(
              child: Text(
                '${formatWeight(set.weight)} kg × ${set.reps} reps',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: set.completed ? colors.onSurface : colors.onSurface,
                  fontWeight:
                      set.completed ? FontWeight.w600 : FontWeight.w400,
                ),
              ),
            ),
            IconButton(
              tooltip: set.completed ? 'Mark incomplete' : 'Mark complete',
              onPressed: onToggle,
              icon: Icon(
                set.completed
                    ? Icons.check_circle
                    : Icons.radio_button_unchecked,
                color: set.completed ? colors.primary : colors.outline,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SetResult {
  const _SetResult({this.weight, this.reps, this.delete = false});

  final double? weight;
  final int? reps;
  final bool delete;
}

class _EditSetDialog extends StatefulWidget {
  const _EditSetDialog({
    required this.title,
    required this.initialWeight,
    required this.initialReps,
    this.allowDelete = false,
  });

  final String title;
  final double initialWeight;
  final int initialReps;
  final bool allowDelete;

  @override
  State<_EditSetDialog> createState() => _EditSetDialogState();
}

class _EditSetDialogState extends State<_EditSetDialog> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _weightController;
  late final TextEditingController _repsController;

  @override
  void initState() {
    super.initState();
    _weightController = TextEditingController(
      text: formatWeight(widget.initialWeight),
    );
    _repsController = TextEditingController(
      text: widget.initialReps.toString(),
    );
  }

  @override
  void dispose() {
    _weightController.dispose();
    _repsController.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    Navigator.of(context).pop(
      _SetResult(
        weight: double.parse(_weightController.text.trim()),
        reps: int.parse(_repsController.text.trim()),
      ),
    );
  }

  void _delete() {
    Navigator.of(context).pop(const _SetResult(delete: true));
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return AlertDialog(
      title: Text(widget.title),
      content: Form(
        key: _formKey,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Expanded(
              child: TextFormField(
                controller: _weightController,
                autofocus: true,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(
                  labelText: 'Weight',
                  suffixText: 'kg',
                  border: OutlineInputBorder(),
                ),
                validator: (String? value) {
                  final double? parsed = double.tryParse((value ?? '').trim());
                  if (parsed == null || parsed < 0) {
                    return 'Invalid';
                  }
                  return null;
                },
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: TextFormField(
                controller: _repsController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Reps',
                  border: OutlineInputBorder(),
                ),
                validator: (String? value) {
                  final int? parsed = int.tryParse((value ?? '').trim());
                  if (parsed == null || parsed < 1) {
                    return 'Invalid';
                  }
                  return null;
                },
                onFieldSubmitted: (String value) => _save(),
              ),
            ),
          ],
        ),
      ),
      actions: <Widget>[
        if (widget.allowDelete)
          TextButton(
            onPressed: _delete,
            child: Text(
              'Delete',
              style: TextStyle(color: theme.colorScheme.error),
            ),
          ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _save,
          child: const Text('Save'),
        ),
      ],
    );
  }
}

class _AddExerciseDialog extends StatefulWidget {
  const _AddExerciseDialog();

  @override
  State<_AddExerciseDialog> createState() => _AddExerciseDialogState();
}

class _AddExerciseDialogState extends State<_AddExerciseDialog> {
  static const List<String> _suggestions = <String>[
    'Bench Press',
    'Squat',
    'Deadlift',
    'Overhead Press',
    'Barbell Row',
    'Pull Up',
    'Bicep Curl',
    'Plank',
  ];

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    Navigator.of(context).pop(_controller.text.trim());
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return AlertDialog(
      title: const Text('Add exercise'),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            TextFormField(
              controller: _controller,
              autofocus: true,
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.done,
              decoration: const InputDecoration(
                labelText: 'Exercise name',
                border: OutlineInputBorder(),
              ),
              validator: (String? value) {
                if ((value ?? '').trim().isEmpty) {
                  return 'Enter a name';
                }
                return null;
              },
              onFieldSubmitted: (String value) => _submit(),
            ),
            const SizedBox(height: 12),
            Text(
              'Quick picks',
              style: theme.textTheme.labelMedium
                  ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: <Widget>[
                for (final String name in _suggestions)
                  ActionChip(
                    label: Text(name),
                    onPressed: () {
                      _controller.text = name;
                      _controller.selection = TextSelection.collapsed(
                        offset: name.length,
                      );
                    },
                  ),
              ],
            ),
          ],
        ),
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _submit,
          child: const Text('Add'),
        ),
      ],
    );
  }
}

class _HistoryView extends StatelessWidget {
  const _HistoryView({required this.store});

  final WorkoutStore store;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;
    final List<WorkoutSession> history = store.history;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      children: <Widget>[
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Icon(
                  Icons.fitness_center,
                  size: 34,
                  color: colors.primary,
                ),
                const SizedBox(height: 12),
                Text(
                  'Ready to train?',
                  style: theme.textTheme.titleLarge
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 4),
                Text(
                  'Track your exercises, sets and reps, then finish to save '
                  'the session to your history.',
                  style: theme.textTheme.bodyMedium
                      ?.copyWith(color: colors.onSurfaceVariant),
                ),
                const SizedBox(height: 16),
                FilledButton.icon(
                  onPressed: store.startWorkout,
                  icon: const Icon(Icons.play_arrow),
                  label: const Text('Start workout'),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 24),
        Row(
          children: <Widget>[
            Text(
              'Recent workouts',
              style: theme.textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
            const Spacer(),
            if (history.isNotEmpty)
              Text(
                '${history.length} saved',
                style: theme.textTheme.labelMedium
                    ?.copyWith(color: colors.onSurfaceVariant),
              ),
          ],
        ),
        const SizedBox(height: 8),
        if (history.isEmpty)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Text(
                'No saved workouts yet. Finish a session to see it here.',
                style: theme.textTheme.bodySmall
                    ?.copyWith(color: colors.onSurfaceVariant),
              ),
            ),
          )
        else
          for (final WorkoutSession session in history)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Card(
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  leading: CircleAvatar(
                    backgroundColor: colors.secondaryContainer,
                    child: Icon(
                      Icons.history,
                      color: colors.onSecondaryContainer,
                    ),
                  ),
                  title: Text(
                    session.name,
                    style: theme.textTheme.titleMedium
                        ?.copyWith(fontWeight: FontWeight.w600),
                  ),
                  subtitle: Text(
                    '${formatDate(session.startedAt)}\n'
                    '${session.exercises.length} exercises · '
                    '${session.totalSets} sets · '
                    '${formatNumber(session.volume)} kg',
                  ),
                  isThreeLine: true,
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (BuildContext routeContext) =>
                            HistoryDetailScreen(
                          store: store,
                          session: session,
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
      ],
    );
  }
}
