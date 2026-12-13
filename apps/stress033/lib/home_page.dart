import 'package:flutter/material.dart';

import 'add_expense_sheet.dart';
import 'models.dart';
import 'store.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key, required this.store});

  final ExpenseStore store;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Expenses')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => showAddExpenseSheet(context, store),
        child: const Icon(Icons.add),
      ),
      body: ListenableBuilder(
        listenable: store,
        builder: (context, _) {
          if (store.expenses.isEmpty) {
            return const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.savings_outlined, size: 48),
                  SizedBox(height: 12),
                  Text('No expenses yet.'),
                  SizedBox(height: 4),
                  Text('Tap + to add one.'),
                ],
              ),
            );
          }
          return Column(
            children: [
              _SummaryCard(
                total: store.total,
                breakdown: store.totalsByCategory,
              ),
              const Divider(height: 1),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.only(bottom: 88),
                  children: [
                    for (final expense in store.expenses)
                      Dismissible(
                        key: ValueKey(expense.id),
                        direction: DismissDirection.endToStart,
                        background: Container(
                          color: Theme.of(context).colorScheme.error,
                          alignment: Alignment.centerRight,
                          padding: const EdgeInsets.only(right: 24),
                          child: const Icon(Icons.delete, color: Colors.white),
                        ),
                        onDismissed: (_) => store.removeExpense(expense.id),
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor:
                                expense.category.color.withValues(alpha: 0.15),
                            foregroundColor: expense.category.color,
                            child: Icon(expense.category.icon),
                          ),
                          title: Text(expense.title),
                          subtitle: Text(expense.category.label),
                          trailing: Text(
                            '\$${expense.amount.toStringAsFixed(2)}',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                        ),
                      ),
                  ],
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
  const _SummaryCard({required this.total, required this.breakdown});

  final double total;
  final Map<ExpenseCategory, double> breakdown;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: const EdgeInsets.all(12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Total spent', style: theme.textTheme.labelMedium),
            Text(
              '\$${total.toStringAsFixed(2)}',
              style: theme.textTheme.headlineMedium
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            if (breakdown.isNotEmpty) ...[
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final entry in breakdown.entries)
                    Chip(
                      avatar: Icon(
                        entry.key.icon,
                        size: 18,
                        color: entry.key.color,
                      ),
                      label: Text(
                        '${entry.key.label} \$${entry.value.toStringAsFixed(2)}',
                      ),
                      visualDensity: VisualDensity.compact,
                    ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
