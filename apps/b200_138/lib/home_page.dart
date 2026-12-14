import 'package:flutter/material.dart';

import 'add_expense_sheet.dart';
import 'expense.dart';

class ExpensesPage extends StatefulWidget {
  const ExpensesPage({super.key});

  @override
  State<ExpensesPage> createState() => _ExpensesPageState();
}

class _ExpensesPageState extends State<ExpensesPage> {
  late final List<Expense> _expenses;
  String? _selectedCategoryId;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _expenses = [
      Expense(
        id: 'seed-1',
        title: 'Weekly groceries',
        amount: 64.20,
        categoryId: 'food',
        date: now.subtract(const Duration(hours: 5)),
      ),
      Expense(
        id: 'seed-2',
        title: 'Bus pass',
        amount: 32.50,
        categoryId: 'transport',
        date: now.subtract(const Duration(days: 1, hours: 2)),
      ),
      Expense(
        id: 'seed-3',
        title: 'Movie night',
        amount: 18.00,
        categoryId: 'fun',
        date: now.subtract(const Duration(days: 3)),
      ),
      Expense(
        id: 'seed-4',
        title: 'Pharmacy',
        amount: 12.80,
        categoryId: 'health',
        date: now.subtract(const Duration(days: 5)),
      ),
    ];
  }

  List<Expense> get _visibleExpenses {
    final filtered = _selectedCategoryId == null
        ? List<Expense>.of(_expenses)
        : _expenses
            .where((expense) => expense.categoryId == _selectedCategoryId)
            .toList();
    filtered.sort((a, b) => b.date.compareTo(a.date));
    return filtered;
  }

  ExpenseCategory? _topCategory(List<Expense> expenses) {
    if (expenses.isEmpty) {
      return null;
    }
    final totals = <String, double>{};
    for (final expense in expenses) {
      totals.update(
        expense.categoryId,
        (value) => value + expense.amount,
        ifAbsent: () => expense.amount,
      );
    }
    var topId = totals.keys.first;
    for (final entry in totals.entries) {
      if (entry.value > totals[topId]!) {
        topId = entry.key;
      }
    }
    return ExpenseCategory.byId(topId);
  }

  Future<void> _openExpenseSheet([Expense? existing]) async {
    final result = await showModalBottomSheet<Expense>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (context) => AddExpenseSheet(
        expense: existing,
        initialCategoryId: _selectedCategoryId,
      ),
    );
    if (result == null || !mounted) {
      return;
    }

    setState(() {
      if (existing == null) {
        _expenses.add(result);
      } else {
        final index = _expenses.indexWhere(
          (expense) => expense.id == existing.id,
        );
        if (index != -1) {
          _expenses[index] = result;
        }
      }
    });

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(existing == null ? 'Expense added' : 'Expense updated'),
        ),
      );
  }

  void _deleteExpense(Expense expense) {
    final index = _expenses.indexWhere((item) => item.id == expense.id);
    if (index == -1) {
      return;
    }
    final removed = _expenses.removeAt(index);
    setState(() {});

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('${removed.title} deleted'),
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () {
              if (!mounted) {
                return;
              }
              setState(() {
                final restoreAt =
                    index > _expenses.length ? _expenses.length : index;
                _expenses.insert(restoreAt, removed);
              });
            },
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final expenses = _visibleExpenses;
    final selected = _selectedCategoryId == null
        ? null
        : ExpenseCategory.byId(_selectedCategoryId!);
    final total = expenses.fold<double>(
      0,
      (sum, expense) => sum + expense.amount,
    );
    final topCategory = _topCategory(expenses);

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 20,
        title: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: scheme.primaryContainer,
                borderRadius: BorderRadius.circular(13),
              ),
              child: Icon(
                Icons.account_balance_wallet_rounded,
                size: 21,
                color: scheme.onPrimaryContainer,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Bound b200_138',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.2,
                    ),
                  ),
                  Text(
                    'Expense tracker',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            onPressed: _openExpenseSheet,
            tooltip: 'Add expense',
            icon: const Icon(Icons.add_rounded),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              child: _SummaryCard(
                total: total,
                count: expenses.length,
                selectedCategory: selected,
                topCategory: topCategory,
                onClearFilter: selected == null
                    ? null
                    : () => setState(() => _selectedCategoryId = null),
              ),
            ),
            const SizedBox(height: 18),
            _CategoryFilterBar(
              selectedId: _selectedCategoryId,
              onSelected: (id) => setState(() => _selectedCategoryId = id),
            ),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 6),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      selected == null
                          ? 'Recent expenses'
                          : '${selected.label} expenses',
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  Text(
                    expenses.isEmpty
                        ? 'Nothing here yet'
                        : 'Tap to edit · Swipe to delete',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: expenses.isEmpty
                  ? _EmptyState(
                      selectedCategory: selected,
                      onAdd: () => _openExpenseSheet(),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 104),
                      itemCount: expenses.length,
                      separatorBuilder: (context, index) =>
                          const SizedBox(height: 10),
                      itemBuilder: (context, index) {
                        final expense = expenses[index];
                        final category =
                            ExpenseCategory.byId(expense.categoryId);
                        return Dismissible(
                          key: ValueKey(expense.id),
                          direction: DismissDirection.endToStart,
                          background: Container(
                            alignment: Alignment.centerRight,
                            padding: const EdgeInsets.only(right: 24),
                            decoration: BoxDecoration(
                              color: scheme.errorContainer,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Icon(
                              Icons.delete_outline_rounded,
                              color: scheme.onErrorContainer,
                            ),
                          ),
                          onDismissed: (direction) => _deleteExpense(expense),
                          child: _ExpenseTile(
                            expense: expense,
                            category: category,
                            onTap: () => _openExpenseSheet(expense),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openExpenseSheet,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Add expense'),
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({
    required this.total,
    required this.count,
    required this.selectedCategory,
    required this.topCategory,
    required this.onClearFilter,
  });

  final double total;
  final int count;
  final ExpenseCategory? selectedCategory;
  final ExpenseCategory? topCategory;
  final VoidCallback? onClearFilter;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final mutedText = scheme.onPrimaryContainer.withValues(alpha: 0.72);

    return ClipRRect(
      borderRadius: BorderRadius.circular(26),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(22),
        color: scheme.primaryContainer,
        child: Stack(
          children: [
            Positioned(
              right: -56,
              top: -68,
              child: Container(
                width: 160,
                height: 160,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: scheme.primary.withValues(alpha: 0.09),
                ),
              ),
            ),
            Positioned(
              right: 36,
              bottom: -74,
              child: Container(
                width: 130,
                height: 130,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: scheme.tertiary.withValues(alpha: 0.08),
                ),
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.receipt_long_rounded,
                      size: 17,
                      color: mutedText,
                    ),
                    const SizedBox(width: 7),
                    Text(
                      selectedCategory == null
                          ? 'ALL EXPENSES'
                          : selectedCategory!.label.toUpperCase(),
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: mutedText,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.1,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  formatMoney(total),
                  style: theme.textTheme.displaySmall?.copyWith(
                    color: scheme.onPrimaryContainer,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -1.2,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  count == 1 ? '1 expense tracked' : '$count expenses tracked',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: scheme.onPrimaryContainer.withValues(alpha: 0.8),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        topCategory == null
                            ? 'No spending to summarize'
                            : selectedCategory == null
                                ? 'Top category · ${topCategory!.emoji} ${topCategory!.label}'
                                : 'Showing ${selectedCategory!.emoji} ${selectedCategory!.label} only',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: mutedText,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    if (onClearFilter != null)
                      TextButton(
                        onPressed: onClearFilter,
                        style: TextButton.styleFrom(
                          foregroundColor: scheme.onPrimaryContainer,
                          visualDensity: VisualDensity.compact,
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                        ),
                        child: const Text('Clear'),
                      ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _CategoryFilterBar extends StatelessWidget {
  const _CategoryFilterBar({
    required this.selectedId,
    required this.onSelected,
  });

  final String? selectedId;
  final ValueChanged<String?> onSelected;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final categories = ExpenseCategory.all;

    return SizedBox(
      height: 42,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: categories.length + 1,
        separatorBuilder: (context, index) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          if (index == 0) {
            final selected = selectedId == null;
            return ChoiceChip(
              selected: selected,
              showCheckmark: false,
              avatar: Icon(
                Icons.apps_rounded,
                size: 16,
                color: selected
                    ? scheme.onSecondaryContainer
                    : scheme.onSurfaceVariant,
              ),
              label: const Text('All'),
              selectedColor: scheme.secondaryContainer,
              labelStyle: TextStyle(
                color: selected
                    ? scheme.onSecondaryContainer
                    : scheme.onSurfaceVariant,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
              ),
              onSelected: (_) => onSelected(null),
            );
          }

          final category = categories[index - 1];
          final selected = selectedId == category.id;
          return ChoiceChip(
            selected: selected,
            showCheckmark: false,
            avatar: Text(category.emoji, style: const TextStyle(fontSize: 14)),
            label: Text(category.label),
            selectedColor: category.color.withValues(alpha: 0.18),
            labelStyle: TextStyle(
              color: selected ? scheme.onSurface : scheme.onSurfaceVariant,
              fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            ),
            side: BorderSide(
              color: selected
                  ? category.color.withValues(alpha: 0.45)
                  : scheme.outlineVariant,
            ),
            onSelected: (_) => onSelected(category.id),
          );
        },
      ),
    );
  }
}

class _ExpenseTile extends StatelessWidget {
  const _ExpenseTile({
    required this.expense,
    required this.category,
    required this.onTap,
  });

  final Expense expense;
  final ExpenseCategory category;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Material(
      color: scheme.surfaceContainerLow,
      borderRadius: BorderRadius.circular(20),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
          child: Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: category.color.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(15),
                ),
                alignment: Alignment.center,
                child: Text(
                  category.emoji,
                  style: const TextStyle(fontSize: 21),
                ),
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      expense.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '${category.label} · ${formatExpenseDate(expense.date)}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Text(
                formatMoney(expense.amount),
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({
    required this.selectedCategory,
    required this.onAdd,
  });

  final ExpenseCategory? selectedCategory;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 100),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: scheme.surfaceContainerHighest,
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: Text(
                selectedCategory?.emoji ?? '🧾',
                style: const TextStyle(fontSize: 34),
              ),
            ),
            const SizedBox(height: 18),
            Text(
              selectedCategory == null
                  ? 'No expenses yet'
                  : 'No ${selectedCategory!.label.toLowerCase()} expenses',
              textAlign: TextAlign.center,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              selectedCategory == null
                  ? 'Add your first expense to start tracking where your money goes.'
                  : 'Add an expense in this category to see it here.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 20),
            FilledButton.tonalIcon(
              onPressed: onAdd,
              icon: const Icon(Icons.add_rounded),
              label: const Text('Add expense'),
            ),
          ],
        ),
      ),
    );
  }
}
