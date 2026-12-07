import 'package:flutter/material.dart';

import '../state.dart';
import '../widgets/transaction_tile.dart';

class TransactionsScreen extends StatefulWidget {
  const TransactionsScreen({super.key});

  @override
  State<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends State<TransactionsScreen> {
  String _filter = 'الكل';

  @override
  Widget build(BuildContext context) {
    final state = BankScope.of(context);
    final categories = <String>['الكل'];
    for (final transaction in state.transactions) {
      if (!categories.contains(transaction.category)) {
        categories.add(transaction.category);
      }
    }
    final visible = _filter == 'الكل'
        ? state.transactions
        : state.transactions
            .where((t) => t.category == _filter)
            .toList(growable: false);

    return Scaffold(
      appBar: AppBar(title: const Text('سجل المعاملات')),
      body: Column(
        children: [
          SizedBox(
            height: 48,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              children: [
                for (final category in categories)
                  Padding(
                    padding: const EdgeInsetsDirectional.only(end: 8),
                    child: ChoiceChip(
                      label: Text(category),
                      selected: _filter == category,
                      onSelected: (_) => setState(() => _filter = category),
                    ),
                  ),
              ],
            ),
          ),
          Expanded(
            child: visible.isEmpty
                ? const _EmptyState()
                : ListView.builder(
                    padding: const EdgeInsets.only(bottom: 16),
                    itemCount: visible.length,
                    itemBuilder: (context, index) =>
                        TransactionTile(transaction: visible[index]),
                  ),
          ),
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.search_off,
            size: 48,
            color: Theme.of(context).colorScheme.outline,
          ),
          const SizedBox(height: 8),
          const Text('لا توجد معاملات في هذا التصنيف'),
        ],
      ),
    );
  }
}
