import 'package:flutter/material.dart';

import '../models/expense.dart';
import '../state/expense_store.dart';
import '../widgets/category_breakdown.dart';
import '../widgets/expense_tile.dart';
import '../widgets/summary_card.dart';
import 'add_expense_sheet.dart';

/// Main screen: summary, category breakdown, filters, and the expense list.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final ExpenseStore _store = ExpenseStore();
  ExpenseCategory? _filter;

  @override
  void dispose() {
    _store.dispose();
    super.dispose();
  }

  Future<void> _openAddExpense() async {
    final Expense? expense = await showModalBottomSheet<Expense>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (BuildContext context) => const AddExpenseSheet(),
    );
    if (expense != null) {
      _store.add(expense);
    }
  }

  void _deleteExpense(Expense expense) {
    _store.remove(expense.id);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('Removed "${expense.title}"'),
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () => _store.add(expense),
          ),
        ),
      );
  }

  void _showAbout() {
    showDialog<void>(
      context: context,
      builder: (BuildContext context) => AlertDialog(
        title: const Text('Bound b200_133'),
        content: const Text(
          'A small expense tracker with categories.\n\n'
          'Tap "Add expense" to record a spend, use the chips to filter, '
          'and swipe a row left (or tap the close icon) to delete it.',
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Got it'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    return AnimatedBuilder(
      animation: _store,
      builder: (BuildContext context, Widget? child) {
        final Map<ExpenseCategory, double> totals = _store.totalsByCategory;
        final ExpenseCategory? topCategory =
            totals.isEmpty ? null : totals.keys.first;
        final List<Expense> expenselist = _filter == null
            ? _store.expenses
            : _store.expenses
                .where((Expense expense) => expense.category == _filter)
                .toList();

        return Scaffold(
          appBar: AppBar(
            toolbarHeight: 68,
            titleSpacing: 20,
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                const Text('Expense Tracker'),
                Text(
                  'Bound b200_133',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                    letterSpacing: 0.4,
                  ),
                ),
              ],
            ),
            actions: <Widget>[
              IconButton(
                tooltip: 'About',
                onPressed: _showAbout,
                icon: const Icon(Icons.info_outline_rounded),
              ),
              const SizedBox(width: 8),
            ],
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: _openAddExpense,
            icon: const Icon(Icons.add_rounded),
            label: const Text('Add expense'),
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 110),
            children: <Widget>[
              SummaryCard(
                total: _store.total,
                count: _store.count,
                topCategory: topCategory,
              ),
              const SizedBox(height: 26),
              _SectionTitle(
                title: 'Spending by category',
                trailing: '${totals.length} categories',
              ),
              const SizedBox(height: 12),
              CategoryBreakdown(totals: totals, total: _store.total),
              const SizedBox(height: 26),
              _SectionTitle(
                title: 'Expenses',
                trailing: '${expenselist.length} shown',
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: 42,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: <Widget>[
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: FilterChip(
                        label: const Text('All'),
                        showCheckmark: false,
                        selected: _filter == null,
                        onSelected: (_) => setState(() => _filter = null),
                      ),
                    ),
                    for (final ExpenseCategory category
                        in ExpenseCategory.values)
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: FilterChip(
                          avatar: Icon(
                            category.icon,
                            size: 17,
                            color: category.color,
                          ),
                          showCheckmark: false,
                          label: Text(category.label),
                          selected: _filter == category,
                          onSelected: (_) => setState(
                            () =>
                                _filter = _filter == category ? null : category,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              if (expenselist.isEmpty)
                _EmptyState(filter: _filter)
              else
                for (final Expense expense in expenselist)
                  ExpenseTile(
                    key: ValueKey<String>(expense.id),
                    expense: expense,
                    onDelete: () => _deleteExpense(expense),
                  ),
            ],
          ),
        );
      },
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title, required this.trailing});

  final String title;
  final String trailing;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Row(
      children: <Widget>[
        Expanded(
          child: Text(
            title,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        Text(
          trailing,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({this.filter});

  final ExpenseCategory? filter;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;
    final String message = filter == null
        ? 'No expenses yet'
        : 'No ${filter!.label.toLowerCase()} expenses';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 44, horizontal: 20),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: colors.outlineVariant),
      ),
      child: Column(
        children: <Widget>[
          Icon(
            filter?.icon ?? Icons.receipt_long_rounded,
            size: 42,
            color: colors.onSurfaceVariant,
          ),
          const SizedBox(height: 12),
          Text(
            message,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Tap "Add expense" to record your first spend.',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall?.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
