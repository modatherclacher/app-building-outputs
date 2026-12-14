import 'package:flutter/material.dart';

import '../models/expense.dart';
import '../state/expense_tracker.dart';
import '../widgets/category_filter_bar.dart';
import '../widgets/expense_tile.dart';
import '../widgets/summary_card.dart';
import 'add_expense_sheet.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final ExpenseTracker _tracker = ExpenseTracker();

  @override
  void dispose() {
    _tracker.dispose();
    super.dispose();
  }

  Future<void> _addExpense() async {
    final expense = await AddExpenseSheet.show(context);
    if (expense == null || !mounted) {
      return;
    }
    _tracker.add(expense);
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(SnackBar(content: Text('Added "${expense.title}"')));
  }

  void _deleteExpense(Expense expense) {
    _tracker.remove(expense.id);
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: Text('Deleted "${expense.title}"'),
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () => _tracker.add(expense),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Expense Tracker',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      body: ListenableBuilder(
        listenable: _tracker,
        builder: (context, _) {
          final expenses = _tracker.visibleExpenses;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                child: SummaryCard(
                  total: _tracker.visibleTotal,
                  count: _tracker.visibleCount,
                  topCategory: _tracker.topCategory,
                ),
              ),
              CategoryFilterBar(
                selected: _tracker.filter,
                onSelected: _tracker.setFilter,
              ),
              const SizedBox(height: 8),
              Expanded(
                child: expenses.isEmpty
                    ? _EmptyState(filter: _tracker.filter)
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 100),
                        itemCount: expenses.length,
                        separatorBuilder: (context, index) =>
                            const SizedBox(height: 8),
                        itemBuilder: (context, index) {
                          final expense = expenses[index];
                          return ExpenseTile(
                            expense: expense,
                            onDeleted: () => _deleteExpense(expense),
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addExpense,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Add expense'),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.filter});

  final ExpenseCategory? filter;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.receipt_long_outlined, size: 72, color: scheme.outline),
            const SizedBox(height: 16),
            Text(
              filter == null
                  ? 'No expenses yet'
                  : 'No ${filter!.label.toLowerCase()} expenses',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'Tap "Add expense" to start tracking your spending.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
