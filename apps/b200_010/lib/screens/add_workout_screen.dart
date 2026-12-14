import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/workout.dart';
import '../state/workout_log.dart';
import '../utils/formatters.dart';

class AddWorkoutScreen extends StatefulWidget {
  final WorkoutLog log;

  const AddWorkoutScreen({super.key, required this.log});

  @override
  State<AddWorkoutScreen> createState() => _AddWorkoutScreenState();
}

class _AddWorkoutScreenState extends State<AddWorkoutScreen> {
  final _exerciseFormKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _nameController = TextEditingController();
  final _setsController = TextEditingController(text: '3');
  final _repsController = TextEditingController(text: '10');
  final _weightController = TextEditingController(text: '0');
  final List<Exercise> _exercises = [];

  @override
  void dispose() {
    _titleController.dispose();
    _nameController.dispose();
    _setsController.dispose();
    _repsController.dispose();
    _weightController.dispose();
    super.dispose();
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  String? _validateName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Enter an exercise name';
    }
    return null;
  }

  String? _validateSets(String? value) {
    final number = int.tryParse(value?.trim() ?? '');
    if (number == null || number < 1 || number > 20) {
      return '1-20';
    }
    return null;
  }

  String? _validateReps(String? value) {
    final number = int.tryParse(value?.trim() ?? '');
    if (number == null || number < 1 || number > 100) {
      return '1-100';
    }
    return null;
  }

  String? _validateWeight(String? value) {
    if (value == null || value.trim().isEmpty) {
      return null;
    }
    final number = double.tryParse(value.trim());
    if (number == null || number < 0 || number > 1000) {
      return '0-1000';
    }
    return null;
  }

  void _addExercise() {
    if (!(_exerciseFormKey.currentState?.validate() ?? false)) {
      return;
    }
    final setCount = int.parse(_setsController.text.trim());
    final reps = int.parse(_repsController.text.trim());
    final weight = double.tryParse(_weightController.text.trim()) ?? 0;

    setState(() {
      _exercises.add(
        Exercise(
          name: _nameController.text.trim(),
          sets: List.generate(
            setCount,
            (_) => ExerciseSet(reps: reps, weight: weight),
          ),
        ),
      );
      _nameController.clear();
      _setsController.text = '3';
      _repsController.text = '10';
      _weightController.text = '0';
    });
    FocusScope.of(context).unfocus();
  }

  void _removeExercise(int index) {
    setState(() => _exercises.removeAt(index));
  }

  void _saveWorkout() {
    if (_exercises.isEmpty) {
      _showMessage('Add at least one exercise first.');
      return;
    }
    final title = _titleController.text.trim();
    final workout = Workout(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      title: title.isEmpty ? 'Workout' : title,
      date: DateTime.now(),
      exercises: List<Exercise>.of(_exercises),
    );
    widget.log.addWorkout(workout);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Log workout')),
      body: Form(
        key: _exerciseFormKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
          children: [
            TextField(
              controller: _titleController,
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(
                labelText: 'Session name',
                hintText: 'e.g. Push Day',
                prefixIcon: Icon(Icons.event_note),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'Add exercise',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    TextFormField(
                      controller: _nameController,
                      textCapitalization: TextCapitalization.words,
                      decoration: const InputDecoration(
                        labelText: 'Exercise',
                        hintText: 'e.g. Bench Press',
                        prefixIcon: Icon(Icons.sports_gymnastics),
                      ),
                      validator: _validateName,
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: _setsController,
                            keyboardType: TextInputType.number,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                            ],
                            decoration: const InputDecoration(
                              labelText: 'Sets',
                            ),
                            validator: _validateSets,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextFormField(
                            controller: _repsController,
                            keyboardType: TextInputType.number,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                            ],
                            decoration: const InputDecoration(
                              labelText: 'Reps per set',
                            ),
                            validator: _validateReps,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _weightController,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: const InputDecoration(
                        labelText: 'Weight (kg, optional)',
                        prefixIcon: Icon(Icons.monitor_weight_outlined),
                      ),
                      validator: _validateWeight,
                    ),
                    const SizedBox(height: 12),
                    Align(
                      alignment: Alignment.centerRight,
                      child: FilledButton.tonalIcon(
                        onPressed: _addExercise,
                        icon: const Icon(Icons.add),
                        label: const Text('Add exercise'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (_exercises.isNotEmpty) ...[
              const SizedBox(height: 24),
              Text(
                'Exercises in this session',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              for (var i = 0; i < _exercises.length; i++)
                Card(
                  child: ListTile(
                    leading: CircleAvatar(
                      child: Text('${i + 1}'),
                    ),
                    title: Text(_exercises[i].name),
                    subtitle: Text(_exerciseSummary(_exercises[i])),
                    trailing: IconButton(
                      tooltip: 'Remove exercise',
                      onPressed: () => _removeExercise(i),
                      icon: const Icon(Icons.delete_outline),
                    ),
                  ),
                ),
            ],
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: FilledButton.icon(
            onPressed: _saveWorkout,
            icon: const Icon(Icons.check),
            label: Text(
              _exercises.isEmpty
                  ? 'Save session'
                  : 'Save session (${_exercises.length})',
            ),
          ),
        ),
      ),
    );
  }

  String _exerciseSummary(Exercise exercise) {
    final first = exercise.sets.first;
    final weight = first.weight > 0
        ? ' · ${formatWeight(first.weight)} kg'
        : '';
    return '${exercise.sets.length} sets · ${first.reps} reps$weight';
  }
}
