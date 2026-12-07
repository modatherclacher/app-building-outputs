import 'package:flutter/material.dart';

import '../models.dart';
import '../state.dart';
import '../utils.dart';

class BillsScreen extends StatefulWidget {
  const BillsScreen({super.key});

  @override
  State<BillsScreen> createState() => _BillsScreenState();
}

class _BillsScreenState extends State<BillsScreen> {
  String _filter = 'الكل';

  @override
  Widget build(BuildContext context) {
    final state = BankScope.of(context);
    final bills = _filter == 'الكل'
        ? state.bills
        : state.bills
            .where((b) => _filter == 'مسددة' ? b.paid : !b.paid)
            .toList(growable: false);
    final unpaidCount = state.bills.where((b) => !b.paid).length;

    return Scaffold(
      appBar: AppBar(title: const Text('دفع الفواتير')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: Row(
              children: [
                for (final option in const ['الكل', 'غير مسددة', 'مسددة'])
                  Padding(
                    padding: const EdgeInsetsDirectional.only(end: 8),
                    child: ChoiceChip(
                      label: Text(option),
                      selected: _filter == option,
                      onSelected: (_) => setState(() => _filter = option),
                    ),
                  ),
              ],
            ),
          ),
          Expanded(
            child: bills.isEmpty
                ? const Center(child: Text('لا توجد فواتير هنا'))
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: bills.length,
                    itemBuilder: (context, index) =>
                        _BillCard(bill: bills[index]),
                  ),
          ),
          if (unpaidCount > 0)
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                unpaidCount == 1
                    ? 'لديك فاتورة واحدة غير مسددة'
                    : 'لديك $unpaidCount فواتير غير مسددة',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
        ],
      ),
    );
  }
}

class _BillCard extends StatelessWidget {
  const _BillCard({required this.bill});

  final Bill bill;

  void _pay(BuildContext context) {
    final state = BankScope.of(context);
    showModalBottomSheet<void>(
      context: context,
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                'اختر حساب الدفع لفاتورة ${bill.name} — ${money(bill.amount)}',
                style: Theme.of(sheetContext).textTheme.titleMedium,
              ),
            ),
            for (final account in state.accounts)
              ListTile(
                leading: Icon(account.icon, color: account.color),
                title: Text(account.name),
                subtitle: Text(money(account.balance)),
                onTap: () {
                  final error =
                      state.payBill(billId: bill.id, accountId: account.id);
                  Navigator.of(sheetContext).pop();
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content:
                          Text(error ?? 'تم سداد ${bill.name} بنجاح'),
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: scheme.primary.withValues(alpha: 0.12),
          foregroundColor: scheme.primary,
          child: Icon(billIcon(bill.category)),
        ),
        title: Text(bill.name),
        subtitle: Text(
          bill.paid
              ? 'مسددة'
              : 'تستحق في ${dateLabel(bill.dueDate)} — ${money(bill.amount)}',
        ),
        trailing: bill.paid
            ? Chip(
                avatar: Icon(
                  Icons.check,
                  size: 16,
                  color: Colors.green.shade700,
                ),
                label: const Text('مسددة'),
              )
            : FilledButton(
                onPressed: () => _pay(context),
                child: const Text('دفع'),
              ),
      ),
    );
  }
}

IconData billIcon(String category) {
  switch (category) {
    case 'كهرباء':
      return Icons.bolt;
    case 'ماء':
      return Icons.water_drop;
    case 'إنترنت':
      return Icons.wifi;
    case 'جوال':
      return Icons.phone_android;
    default:
      return Icons.receipt_outlined;
  }
}
