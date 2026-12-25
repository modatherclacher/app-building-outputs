import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models.dart';
import '../store_state.dart';
import '../utils.dart';
import '../widgets/common.dart';
import '../widgets/order_details_sheet.dart';

class AdminOrdersTab extends StatefulWidget {
  const AdminOrdersTab({super.key, required this.state});

  final StoreState state;

  @override
  State<AdminOrdersTab> createState() => _AdminOrdersTabState();
}

class _AdminOrdersTabState extends State<AdminOrdersTab> {
  OrderStatus? _filter;

  Future<void> _openStatusSheet(Order order) async {
    final state = widget.state;
    final selected = await showDetentSheet<OrderStatus>(
      context,
      expanded: false,
      builder: (sheetContext, controller) {
        return ListView(
          controller: controller,
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
          children: [
            Text(
              'تحديث حالة الطلب',
              style: Theme.of(sheetContext).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w900,
                  ),
            ),
            const SizedBox(height: 4),
            Text(
              '${order.id} • ${order.customerName}',
              style: Theme.of(sheetContext).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(sheetContext).colorScheme.onSurfaceVariant,
                  ),
            ),
            const SizedBox(height: 14),
            for (final status in OrderStatus.values)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: _StatusOptionTile(
                  status: status,
                  selected: order.status == status,
                  onTap: () {
                    if (order.status == status) {
                      Navigator.of(sheetContext).pop();
                    } else {
                      Navigator.of(sheetContext).pop(status);
                    }
                  },
                ),
              ),
            const SizedBox(height: 8),
            Text(
              'سيتم إرسال تحديث الحالة إلى بوت الطلبات فوراً.',
              style: Theme.of(sheetContext).textTheme.bodySmall?.copyWith(
                    color: Theme.of(sheetContext).colorScheme.onSurfaceVariant,
                  ),
            ),
          ],
        );
      },
    );
    if (selected == null || !mounted) {
      return;
    }
    HapticFeedback.selectionClick();
    state.changeOrderStatus(order.id, selected);
    showAppSnack(
      context,
      'تم تحديث حالة الطلب ${order.id} إلى «${selected.label}»',
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final allOrders = state.orders;
    final filtered = _filter == null
        ? allOrders
        : allOrders.where((order) => order.status == _filter).toList();

    return ListView(
      primary: false,
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
      children: [
        Text(
          'إدارة الطلبات',
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w900,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'راجع الطلبات الواردة وحدّث حالتها. كل تغيير يصل إلى بوت الطلبات.',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: scheme.onSurfaceVariant,
            height: 1.5,
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            ChoiceChip(
              label: Text('الكل (${allOrders.length})'),
              selected: _filter == null,
              onSelected: (_) {
                HapticFeedback.selectionClick();
                setState(() => _filter = null);
              },
            ),
            for (final status in OrderStatus.values)
              ChoiceChip(
                label: Text(
                  '${status.label} (${state.countByStatus(status)})',
                ),
                selected: _filter == status,
                onSelected: (_) {
                  HapticFeedback.selectionClick();
                  setState(() => _filter = status);
                },
              ),
          ],
        ),
        const SizedBox(height: 16),
        if (filtered.isEmpty)
          EmptyState(
            icon: Icons.filter_alt_off_outlined,
            title: 'لا توجد طلبات بهذه الحالة',
            message: 'اختر حالة أخرى أو اعرض جميع الطلبات لمتابعة العمل.',
            actionLabel: 'عرض جميع الطلبات',
            onAction: () => setState(() => _filter = null),
          )
        else
          for (var i = 0; i < filtered.length; i++)
            Padding(
              padding: EdgeInsets.only(
                bottom: i == filtered.length - 1 ? 0 : 12,
              ),
              child: _AdminOrderCard(
                order: filtered[i],
                onStatusTap: () => _openStatusSheet(filtered[i]),
                onDetailsTap: () => showOrderDetailsSheet(
                  context,
                  state,
                  filtered[i],
                  admin: true,
                ),
              ),
            ),
      ],
    );
  }
}

class _StatusOptionTile extends StatelessWidget {
  const _StatusOptionTile({
    required this.status,
    required this.selected,
    required this.onTap,
  });

  final OrderStatus status;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final palette = statusPalette(context, status);
    final subtitle = switch (status) {
      OrderStatus.pending => 'بانتظار المراجعة والتأكيد',
      OrderStatus.processing => 'قيد التنفيذ حالياً',
      OrderStatus.completed => 'تم التسليم بنجاح',
      OrderStatus.cancelled => 'تم إلغاء الطلب',
    };
    return Material(
      color: selected ? scheme.secondaryContainer : scheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: selected ? scheme.primary : scheme.outlineVariant,
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: palette.bg,
                  shape: BoxShape.circle,
                ),
                child: Icon(status.icon, size: 20, color: palette.fg),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      status.label,
                      style: theme.textTheme.bodyLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: selected
                            ? scheme.onSecondaryContainer
                            : scheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: selected
                            ? scheme.onSecondaryContainer.withValues(alpha: 0.8)
                            : scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              if (selected) ...[
                const SizedBox(width: 8),
                Icon(Icons.check_circle_rounded, color: scheme.primary),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _AdminOrderCard extends StatelessWidget {
  const _AdminOrderCard({
    required this.order,
    required this.onStatusTap,
    required this.onDetailsTap,
  });

  final Order order;
  final VoidCallback onStatusTap;
  final VoidCallback onDetailsTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    order.id,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                StatusBadge(status: order.status),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.person_outline_rounded,
                  size: 17,
                  color: scheme.onSurfaceVariant,
                ),
                const SizedBox(width: 5),
                Expanded(
                  child: Text(
                    '${order.customerName} • ${order.contact}',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      height: 1.4,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              order.itemsSummary,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
                height: 1.45,
              ),
            ),
            const SizedBox(height: 10),
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 8,
              runSpacing: 6,
              children: [
                Text(
                  formatShortDateTime(order.createdAt),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                Text(
                  formatPrice(order.total),
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: scheme.primary,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                FilledButton.tonalIcon(
                  onPressed: onStatusTap,
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(48, 46),
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                  ),
                  icon: const Icon(Icons.edit_calendar_outlined, size: 18),
                  label: const Text('تحديث الحالة'),
                ),
                TextButton.icon(
                  onPressed: onDetailsTap,
                  icon: const Icon(Icons.receipt_long_outlined, size: 18),
                  label: const Text('التفاصيل'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
