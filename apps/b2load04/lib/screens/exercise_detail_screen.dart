import 'package:flutter/material.dart';

import '../models.dart';
import '../store.dart';

class ExerciseDetailScreen extends StatelessWidget {
  const ExerciseDetailScreen({super.key, required this.store, required this.exerciseId});

  final WorkoutStore store;
  final String exerciseId;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: ListenableBuilder(
          listenable: store,
          builder: (context, _) => Text(store.byId(exerciseId)?.name ?? 'Exercise'),
        ),
      ),
      body: ListenableBuilder(
        listenable: store,
        builder: (context, _) {
          final exercise = store.byId(exerciseId);
          if (exercise == null) {
            return const Center(child: Text('Exercise deleted'));
          }
          final sets = exercise.sets;
          if (sets.isEmpty) {
            return const Center(
              child: Text('No sets yet.\nTap + to log your first set.', textAlign: TextAlign.center),
            );
          }
          return Column(
            children: [
              Card(
                margin: const EdgeInsets.fromLTRB(12, 12, 12, 4),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      Column(
                        children: [
                          Text('${exercise.setsDone} / ${sets.length}',
                              style: Theme.of(context).textTheme.titleLarge),
                          const Text('sets done'),
                        ],
                      ),
                      Column(
                        children: [
                          Text('${exercise.totalVolume} kg',
                              style: Theme.of(context).textTheme.titleLarge),
                          const Text('total volume'),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.all(8),
                  itemCount: sets.length,
                  itemBuilder: (context, index) {
                    final set = sets[index];
                    return Card(
                      child: ListTile(
                        leading: Checkbox(
                          value: set.done,
                          onChanged: (_) => store.toggleSet(exerciseId, set.id),
                        ),
                        title: Text('Set ${index + 1}'),
                        subtitle: Text(
                          '${formatWeight(set.weightKg)} kg × ${set.reps} reps'
                          '${set.done ? ' · done' : ''}',
                        ),
                        trailing: IconButton(
                          icon: const Icon(Icons.delete_outline),
                          tooltip: 'Delete set',
                          onPressed: () => store.removeSet(exerciseId, set.id),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddSetDialog(context),
        child: const Icon(Icons.add),
      ),
    );
  }

  Future<void> _showAddSetDialog(BuildContext context) async {
    final last = store.byId(exerciseId)?.sets.lastOrNull;
    final result = await showDialog<(double, int)>(
      context: context,
      builder: (_) => _AddSetDialog(
        initialWeight: last?.weightKg,
        initialReps: last?.reps,
      ),
    );
    if (result != null) {
      store.addSet(exerciseId, weightKg: result.$1, reps: result.$2);
    }
  }
}

class _AddSetDialog extends StatefulWidget {
  const _AddSetDialog({this.initialWeight, this.initialReps});

  final double? initialWeight;
  final int? initialReps;

  @override
  State<_AddSetDialog> createState() => _AddSetDialogState();
}

class _AddSetDialogState extends State<_AddSetDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _weight =
      TextEditingController(text: widget.initialWeight == null ? '' : formatWeight(widget.initialWeight!));
  late final TextEditingController _reps =
      TextEditingController(text: widget.initialReps?.toString() ?? '');

  @override
  void dispose() {
    _weight.dispose();
    _reps.dispose();
    super.dispose();
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    Navigator.of(context).pop((
      double.parse(_weight.text.replaceAll(',', '.')),
      int.parse(_reps.text),
    ));
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Add set'),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _weight,
              autofocus: true,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(labelText: 'Weight (kg)'),
              validator: (value) {
                final weight = double.tryParse((value ?? '').replaceAll(',', '.'));
                if (weight == null || weight <= 0) return 'Enter a valid weight';
                return null;
              },
              onFieldSubmitted: (_) => _submit(),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _reps,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Reps'),
              validator: (value) {
                final reps = int.tryParse(value ?? '');
                if (reps == null || reps <= 0) return 'Enter valid reps';
                return null;
              },
              onFieldSubmitted: (_) => _submit(),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(onPressed: _submit, child: const Text('Add set')),
      ],
    );
  }
}
