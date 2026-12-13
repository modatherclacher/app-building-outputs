import 'package:flutter/material.dart';

import '../models/expense.dart';
import '../state/expense_store.dart';
import 'add_expense_sheet.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.store});

  final ExpenseStore store;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Expense Tracker'),
        backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest,
      ),
      floatingActionButton: FloatingActionButton(
        tooltip: 'Add expense',
        onPressed: () => showAddExpenseSheet(context, store),
        child: const Icon(Icons.add),
      ),
      body: ListenableBuilder(
        listenable: store,
        builder: (context, _) {
          final expenses = store.expenses;
          final scheme = Theme.of(context).colorScheme;
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
            children: [
              _TotalCard(
                total: store.total,
                count: expenses.length,
              ),
              const SizedBox(height: 16),
              if (store.totalsByCategory.isNotEmpty) ...[
                Text(
                  'By category',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                Card(
                  margin: EdgeInsets.zero,
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      children: store.totalsByCategory.entries
                          .map((entry) => _CategoryRow(
                                category: entry.key,
                                amount: entry.value,
                                total: store.total,
                              ))
                          .toList(),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
              ],
              Text(
                'All expenses',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              if (expenses.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 48),
                  child: Center(
                    child: Text(
                      'No expenses yet.\nTap + to add your first one.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: scheme.onSurfaceVariant),
                    ),
                  ),
                )
              else
                Card(
                  margin: EdgeInsets.zero,
                  clipBehavior: Clip.antiAlias,
                  child: Column(
                    children: expenses
                        .map((expense) => _ExpenseTile(
                              store: store,
                              expense: expense,
                            ))
                        .toList(),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _TotalCard extends StatelessWidget {
  const _TotalCard({required this.total, required this.count});

  final double total;
  final int count;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      margin: EdgeInsets.zero,
      color: scheme.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Total spent',
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    color: scheme.onPrimaryContainer,
                  ),
            ),
            const SizedBox(height: 4),
            Text(
              amountLabel(total),
              style: Theme.of(context)
                      .textTheme
                      .headlineLarge
                      ?.copyWith(color: scheme.onPrimaryContainer) ??
                  const TextStyle(fontSize: 32),
            ),
            const SizedBox(height: 4),
            Text(
              '$count expense${count == 1 ? '' : 's'}',
              style: TextStyle(color: scheme.onPrimaryContainer),
            ),
          ],
        ),
      ),
    );
  }
}

class _CategoryRow extends StatelessWidget {
  const _CategoryRow({
    required this.category,
    required this.amount,
    required this.total,
  });

  final ExpenseCategory category;
  final double amount;
  final double total;

  @override
  Widget build(BuildContext context) {
    final fraction = total > 0 ? (amount / total).clamp(0.0, 1.0) : 0.0;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Icon(category.icon, size: 20, color: category.color),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(child: Text(category.label)),
                    Text(amountLabel(amount)),
                  ],
                ),
                const SizedBox(height: 4),
                LinearProgressIndicator(
                  value: fraction,
                  minHeight: 6,
                  borderRadius: BorderRadius.circular(3),
                  color: category.color,
                  backgroundColor:
                      Theme.of(context).colorScheme.surfaceContainerHighest,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ExpenseTile extends StatelessWidget {
  const _ExpenseTile({required this.store, required this.expense});

  final ExpenseStore store;
  final Expense expense;

  @override
  Widget build(BuildContext context) {
    final date =
        '${expense.date.year}-${expense.date.month.toString().padLeft(2, '0')}-${expense.date.day.toString().padLeft(2, '0')}';
    return ListTile(
      leading: CircleAvatar(
        backgroundColor: expense.category.color.withValues(alpha: 0.18),
        foregroundColor: expense.category.color,
        child: Icon(expense.category.icon, size: 20),
      ),
      title: Text(expense.title),
      subtitle: Text('${expense.category.label} · $date'),
      trailing: Text(
        amountLabel(expense.amount),
        style: Theme.of(context).textTheme.titleMedium,
      ),
      onLongPress: () => store.removeExpense(expense.id),
    );
  }
}
