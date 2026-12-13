import 'package:flutter/material.dart';

import 'add_expense_sheet.dart';
import 'expense.dart';
import 'expense_store.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, this.store});

  final ExpenseStore? store;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late final ExpenseStore _store = widget.store ?? ExpenseStore();

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _store,
      builder: (context, _) {
        final expenses = _store.expenses;
        return Scaffold(
          appBar: AppBar(
            title: const Text('Expenses'),
            actions: [
              Padding(
                padding: const EdgeInsets.only(right: 16),
                child: Text(
                  'Total ${formatAmount(_store.total)}',
                  style: Theme.of(context)
                      .textTheme
                      .titleMedium
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => showAddExpenseSheet(context, _store),
            icon: const Icon(Icons.add_rounded),
            label: const Text('Add expense'),
          ),
          body: Column(
            children: [
              _CategorySummary(store: _store),
              const Divider(height: 1),
              Expanded(
                child: expenses.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.savings_outlined,
                              size: 64,
                              color: Theme.of(context).colorScheme.outline,
                            ),
                            const SizedBox(height: 12),
                            const Text(
                              'No expenses yet.\nTap "Add expense" to get started.',
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.only(bottom: 88),
                        itemCount: expenses.length,
                        itemBuilder: (context, index) {
                          final expense = expenses[index];
                          return _ExpenseTile(
                            expense: expense,
                            store: _store,
                          );
                        },
                      ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _CategorySummary extends StatelessWidget {
  const _CategorySummary({required this.store});

  final ExpenseStore store;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 128,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        children: [
          for (final category in ExpenseCategory.values)
            _CategoryCard(
              category: category,
              total: store.totalFor(category),
            ),
        ],
      ),
    );
  }
}

class _CategoryCard extends StatelessWidget {
  const _CategoryCard({required this.category, required this.total});

  final ExpenseCategory category;
  final double total;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: SizedBox(
        width: 108,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircleAvatar(
                radius: 16,
                backgroundColor: category.color.withValues(alpha: 0.18),
                foregroundColor: category.color,
                child: Icon(category.icon, size: 18),
              ),
              const SizedBox(height: 6),
              Text(
                category.label,
                style: theme.textTheme.labelMedium,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              Text(
                formatAmount(total),
                style: theme.textTheme.labelLarge
                    ?.copyWith(fontWeight: FontWeight.w600),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ExpenseTile extends StatelessWidget {
  const _ExpenseTile({required this.expense, required this.store});

  final Expense expense;
  final ExpenseStore store;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Dismissible(
      key: ValueKey(expense.id),
      direction: DismissDirection.endToStart,
      background: Container(
        color: theme.colorScheme.errorContainer,
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 24),
        child: Icon(
          Icons.delete_outline_rounded,
          color: theme.colorScheme.onErrorContainer,
        ),
      ),
      onDismissed: (_) {
        final removed = store.removeExpense(expense.id);
        if (removed == null) return;
        final (index, removedExpense) = removed;
        final messenger = ScaffoldMessenger.of(context);
        messenger
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text('Deleted "${removedExpense.title}"'),
              action: SnackBarAction(
                label: 'Undo',
                onPressed: () => store.insertExpense(index, removedExpense),
              ),
            ),
          );
      },
      child: Card(
        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        child: ListTile(
          leading: CircleAvatar(
            backgroundColor: expense.category.color.withValues(alpha: 0.18),
            foregroundColor: expense.category.color,
            child: Icon(expense.category.icon, size: 20),
          ),
          title: Text(
            expense.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          subtitle: Text(
            '${expense.category.label} \u00b7 ${expense.date.month}/${expense.date.day}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          trailing: Text(
            formatAmount(expense.amount),
            style: theme.textTheme.titleMedium
                ?.copyWith(fontWeight: FontWeight.w600),
          ),
        ),
      ),
    );
  }
}
