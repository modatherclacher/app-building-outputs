import 'package:flutter/material.dart';

import 'habit.dart';
import 'habit_store.dart';

const _emojiChoices = [
  '✅', '💧', '🧘', '📚', '🚶', '💪', '🥗', '😴', '🧹', '🎸',
];
const _weekdayLetters = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final HabitStore _store = HabitStore();
  final TextEditingController _nameController = TextEditingController();
  String _selectedEmoji = _emojiChoices.first;

  @override
  void dispose() {
    _nameController.dispose();
    _store.dispose();
    super.dispose();
  }

  void _submitNewHabit() {
    final name = _nameController.text.trim();
    if (name.isEmpty) return;
    _store.addHabit(name, _selectedEmoji);
    Navigator.of(context).pop();
  }

  Future<void> _openAddSheet() async {
    setState(() => _selectedEmoji = _emojiChoices.first);
    _nameController.clear();
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) {
        return Padding(
          padding: EdgeInsets.only(
            left: 16,
            right: 16,
            top: 16,
            bottom: 16 + MediaQuery.of(sheetContext).viewInsets.bottom,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'New habit',
                style: Theme.of(sheetContext).textTheme.titleLarge,
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _nameController,
                autofocus: true,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  labelText: 'What do you want to do daily?',
                  border: OutlineInputBorder(),
                ),
                onSubmitted: (_) => _submitNewHabit(),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final emoji in _emojiChoices)
                    ChoiceChip(
                      label: Text(emoji, style: const TextStyle(fontSize: 18)),
                      selected: _selectedEmoji == emoji,
                      onSelected: (_) =>
                          setState(() => _selectedEmoji = emoji),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: _submitNewHabit,
                icon: const Icon(Icons.check),
                label: const Text('Add habit'),
              ),
              SizedBox(height: MediaQuery.of(sheetContext).padding.bottom),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _store,
      builder: (context, _) {
        return Scaffold(
          appBar: AppBar(
            title: const Text('Stress stress022'),
            actions: [
              IconButton(
                tooltip: "Reset today's checks",
                onPressed:
                    _store.doneToday == 0 ? null : _store.resetToday,
                icon: const Icon(Icons.restart_alt),
              ),
            ],
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: _openAddSheet,
            icon: const Icon(Icons.add),
            label: const Text('New habit'),
          ),
          body: _store.isEmpty
              ? const _EmptyState()
              : ListView(
                  padding: const EdgeInsets.fromLTRB(12, 12, 12, 88),
                  children: [
                    _progressCard(context),
                    const SizedBox(height: 12),
                    _weekCard(context),
                    const SizedBox(height: 16),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: Text(
                        "Today's checklist",
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ),
                    const SizedBox(height: 8),
                    for (final habit in _store.habits) _habitTile(habit),
                  ],
                ),
        );
      },
    );
  }

  Widget _progressCard(BuildContext context) {
    final percent = (_store.progress * 100).round();
    final subtitle = _store.doneToday == _store.total
        ? 'All done — great job! 🎉'
        : 'Keep going, you are doing great.';
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            SizedBox(
              width: 56,
              height: 56,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  CircularProgressIndicator(
                    value: _store.progress,
                    strokeWidth: 5,
                  ),
                  Text('$percent%'),
                ],
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${_store.doneToday} of ${_store.total} done today',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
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

  Widget _weekCard(BuildContext context) {
    final now = DateTime.now();
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
        child: Row(
          children: [
            for (var i = 6; i >= 0; i--)
              _dayChip(context, now.subtract(Duration(days: i)), i == 0),
          ],
        ),
      ),
    );
  }

  Widget _dayChip(BuildContext context, DateTime day, bool isToday) {
    final done = _store.doneOn(dayKey(day));
    final total = _store.total;
    final fraction = total == 0 ? 0.0 : done / total;
    final complete = total > 0 && done == total;
    final letterStyle = TextStyle(
      fontSize: 12,
      fontWeight: isToday ? FontWeight.bold : FontWeight.w500,
      color: isToday ? Theme.of(context).colorScheme.primary : null,
    );
    return Expanded(
      child: Column(
        children: [
          Text(_weekdayLetters[day.weekday - 1], style: letterStyle),
          const SizedBox(height: 6),
          SizedBox(
            width: 30,
            height: 30,
            child: Stack(
              alignment: Alignment.center,
              children: [
                CircularProgressIndicator(value: fraction, strokeWidth: 3),
                Text(complete ? '✓' : '$done',
                    style: const TextStyle(fontSize: 11)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _habitTile(Habit habit) {
    final done = habit.isDoneOn(_store.todayKey);
    final streak = habit.currentStreak;
    return Dismissible(
      key: ValueKey(habit.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 24),
        color: Colors.red,
        child: const Icon(Icons.delete, color: Colors.white),
      ),
      onDismissed: (_) => _store.removeHabit(habit.id),
      child: Card(
        margin: const EdgeInsets.only(bottom: 8),
        child: ListTile(
          leading: Text(habit.emoji, style: const TextStyle(fontSize: 26)),
          title: Text(
            habit.name,
            style: TextStyle(
              decoration:
                  done ? TextDecoration.lineThrough : TextDecoration.none,
            ),
          ),
          subtitle: Text(
            streak >= 2
                ? '🔥 $streak-day streak'
                : done
                    ? 'Nice — see you tomorrow!'
                    : 'Check it off today',
          ),
          trailing: Checkbox(
            value: done,
            onChanged: (_) => _store.toggle(habit.id),
          ),
          onTap: () => _store.toggle(habit.id),
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('🗓️', style: TextStyle(fontSize: 48)),
            const SizedBox(height: 12),
            Text('No habits yet',
                style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            Text(
              'Tap "New habit" below to start building your daily checklist.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
