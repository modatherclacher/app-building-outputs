import 'package:flutter/material.dart';

import '../models.dart';
import '../utils.dart';

class TransactionTile extends StatelessWidget {
  const TransactionTile({super.key, required this.transaction});

  final Transaction transaction;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final incoming = transaction.amount >= 0;
    final amountColor = incoming ? Colors.green.shade700 : scheme.error;
    return ListTile(
      leading: CircleAvatar(
        backgroundColor: scheme.primary.withValues(alpha: 0.12),
        foregroundColor: scheme.primary,
        child: Icon(categoryIcon(transaction.category)),
      ),
      title: Text(
        transaction.title,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      subtitle: Text(
        '${dateLabel(transaction.date)} • ${timeLabel(transaction.date)}',
      ),
      trailing: Text(
        '${incoming ? '+' : '-'}${formatAmount(transaction.amount.abs())} ر.س',
        style: TextStyle(
          color: amountColor,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}

IconData categoryIcon(String category) {
  switch (category) {
    case 'تحويلات':
      return Icons.swap_horiz;
    case 'فواتير':
      return Icons.receipt_long;
    case 'مشتريات':
      return Icons.shopping_bag_outlined;
    case 'رواتب':
      return Icons.payments_outlined;
    case 'سحب نقدي':
      return Icons.local_atm_outlined;
    case 'مطاعم':
      return Icons.restaurant_outlined;
    case 'مواصلات':
      return Icons.local_gas_station_outlined;
    default:
      return Icons.receipt_outlined;
  }
}
