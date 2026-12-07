import 'package:flutter/material.dart';

import '../state.dart';
import '../utils.dart';
import '../widgets/transaction_tile.dart';

class TransferScreen extends StatefulWidget {
  const TransferScreen({super.key});

  @override
  State<TransferScreen> createState() => _TransferScreenState();
}

class _TransferScreenState extends State<TransferScreen> {
  final TextEditingController _amountController = TextEditingController();
  String? _fromId;
  String? _toId;
  String? _error;

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  void _submit() {
    final amount =
        double.tryParse(_amountController.text.trim().replaceAll(',', ''));
    if (amount == null || amount <= 0) {
      setState(() => _error = 'أدخل مبلغاً صحيحاً');
      return;
    }
    final error = BankScope.of(context)
        .transfer(fromId: _fromId!, toId: _toId!, amount: amount);
    if (error != null) {
      setState(() => _error = error);
      return;
    }
    setState(() => _error = null);
    _amountController.clear();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('تم التحويل بنجاح'),
        behavior: SnackBarBehavior.floating,
      ),
    );
    Navigator.of(context).maybePop();
  }

  @override
  Widget build(BuildContext context) {
    final state = BankScope.of(context);
    final accounts = state.accounts;
    _fromId ??= accounts.first.id;
    _toId ??= accounts.last.id;

    final recentTransfers = state.transactions
        .where((t) => t.category == 'تحويلات')
        .take(4)
        .toList(growable: false);

    return Scaffold(
      appBar: AppBar(title: const Text('تحويل الأموال')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        children: [
          DropdownButtonFormField<String>(
            key: ValueKey('from-$_fromId'),
            initialValue: _fromId,
            decoration: const InputDecoration(
              labelText: 'من حساب',
              prefixIcon: Icon(Icons.upload_outlined),
              border: OutlineInputBorder(),
            ),
            items: [
              for (final account in accounts)
                DropdownMenuItem(
                  value: account.id,
                  child: Text(
                    '${account.name} — ${money(account.balance)}',
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
            ],
            onChanged: (value) => setState(() => _fromId = value),
          ),
          Center(
            child: IconButton(
              onPressed: () => setState(() {
                final temp = _fromId;
                _fromId = _toId;
                _toId = temp;
              }),
              icon: const Icon(Icons.swap_vert),
              tooltip: 'تبديل الحسابين',
            ),
          ),
          DropdownButtonFormField<String>(
            key: ValueKey('to-$_toId'),
            initialValue: _toId,
            decoration: const InputDecoration(
              labelText: 'إلى حساب',
              prefixIcon: Icon(Icons.download_outlined),
              border: OutlineInputBorder(),
            ),
            items: [
              for (final account in accounts)
                DropdownMenuItem(
                  value: account.id,
                  child: Text(account.name),
                ),
            ],
            onChanged: (value) => setState(() => _toId = value),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _amountController,
            keyboardType:
                const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(
              labelText: 'المبلغ',
              suffixText: 'ر.س',
              border: OutlineInputBorder(),
            ),
          ),
          if (_error != null) ...[
            const SizedBox(height: 12),
            Row(
              children: [
                Icon(
                  Icons.error_outline,
                  color: Theme.of(context).colorScheme.error,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    _error!,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                ),
              ],
            ),
          ],
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: _submit,
            icon: const Icon(Icons.send),
            label: const Text('تأكيد التحويل'),
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(52),
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'آخر التحويلات',
            style: Theme.of(context)
                .textTheme
                .titleMedium
                ?.copyWith(fontWeight: FontWeight.bold),
          ),
          if (recentTransfers.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 16),
              child: Text('لا توجد تحويلات سابقة بعد'),
            )
          else
            ...recentTransfers.map(
              (transaction) => TransactionTile(transaction: transaction),
            ),
        ],
      ),
    );
  }
}
