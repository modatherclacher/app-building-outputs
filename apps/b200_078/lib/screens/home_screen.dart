import 'package:flutter/material.dart';

import '../models/expense.dart';
import '../state/expense_tracker.dart';
import '../utils/formatters.dart';
import 'add_expense_sheet.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.tracker});

  final ExpenseTracker tracker;

  Future<void> _openAddSheet(BuildContext context) async {
    final Expense? expense = await showModalBottomSheet<Expense>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (BuildContext context) => const AddExpenseSheet(),
    );
    if (expense == null) {
      return;
    }
    tracker.addExpense(expense);
    if (!context.mounted) {
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Added "${expense.title}"')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return ListenableBuilder(
      listenable: tracker,
      builder: (BuildContext context, Widget? child) {
        final List<Expense> expenses = tracker.filteredExpenses;
        return Scaffold(
          appBar: AppBar(title: const Text('Expense Tracker')),
          body: Column(
            children: <Widget>[
              _SummaryCard(tracker: tracker),
              _CategoryFilters(tracker: tracker),
              const SizedBox(height: 4),
              Expanded(
                child: expenses.isEmpty
                    ? _EmptyState(filter: tracker.filter)
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
                        itemCount: expenses.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 8),
                        itemBuilder: (BuildContext context, int index) {
                          final Expense expense = expenses[index];
                          return Dismissible(
                            key: ValueKey<String>(expense.id),
                            direction: DismissDirection.endToStart,
                            background: Container(
                              alignment: Alignment.centerRight,
                              padding: const EdgeInsets.only(right: 24),
                              decoration: BoxDecoration(
                                color: theme.colorScheme.errorContainer,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Icon(
                                Icons.delete_outline,
                                color: theme.colorScheme.onErrorContainer,
                              ),
                            ),
                            onDismissed: (_) {
                              tracker.removeExpense(expense.id);
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content:
                                      Text('Deleted "${expense.title}"'),
                                ),
                              );
                            },
                            child: Card(
                              margin: EdgeInsets.zero,
                              child: ListTile(
                                leading: CircleAvatar(
                                  backgroundColor: expense.category.color
                                      .withValues(alpha: 0.15),
                                  child: Icon(
                                    expense.category.icon,
                                    color: expense.category.color,
                                  ),
                                ),
                                title: Text(expense.title),
                                subtitle: Text(
                                  '${expense.category.label} · '
                                  '${formatDate(expense.date)}',
                                ),
                                trailing: Text(
                                  formatMoney(expense.amount),
                                  style: theme.textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => _openAddSheet(context),
            icon: const Icon(Icons.add),
            label: const Text('Add Expense'),
          ),
        );
      },
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({required this.tracker});

  final ExpenseTracker tracker;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ExpenseCategory? filter = tracker.filter;
    final double total = tracker.filteredTotal;
    final int count = tracker.filteredExpenses.length;
    final Color onCard = theme.colorScheme.onPrimaryContainer;

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 12),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[
            theme.colorScheme.primaryContainer,
            theme.colorScheme.secondaryContainer,
          ],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            filter == null ? 'Total spent' : '${filter.label} total',
            style: theme.textTheme.labelLarge?.copyWith(color: onCard),
          ),
          const SizedBox(height: 6),
          Text(
            formatMoney(total),
            style: theme.textTheme.displaySmall?.copyWith(
              fontWeight: FontWeight.bold,
              color: onCard,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: <Widget>[
              Icon(Icons.receipt_long, size: 16, color: onCard),
              const SizedBox(width: 4),
              Text(
                '$count expense${count == 1 ? '' : 's'}',
                style: theme.textTheme.bodyMedium?.copyWith(color: onCard),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _CategoryFilters extends StatelessWidget {
  const _CategoryFilters({required this.tracker});

  final ExpenseTracker tracker;

  @override
  Widget build(BuildContext context) {
    final List<ExpenseCategory?> filters = <ExpenseCategory?>[
      null,
      ...ExpenseCategory.values,
    ];
    return SizedBox(
      height: 52,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: filters.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (BuildContext context, int index) {
          final ExpenseCategory? category = filters[index];
          return ChoiceChip(
            label: Text(category?.label ?? 'All'),
            selected: tracker.filter == category,
            onSelected: (_) => tracker.setFilter(category),
          );
        },
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({this.filter});

  final ExpenseCategory? filter;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(
              Icons.savings_outlined,
              size: 64,
              color: theme.colorScheme.outline,
            ),
            const SizedBox(height: 12),
            Text(
              filter == null ? 'No expenses yet' : 'No ${filter!.label} expenses',
              style: theme.textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 4),
            Text(
              'Tap "Add Expense" to record one.',
              style: theme.textTheme.bodySmall,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
