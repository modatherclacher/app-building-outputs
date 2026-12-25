import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models.dart';
import '../store_state.dart';
import '../utils.dart';
import 'common.dart';

Future<void> showOrderDetailsSheet(
  BuildContext context,
  StoreState state,
  Order order, {
  bool admin = false,
}) {
  return showDetentSheet<void>(
    context,
    builder: (sheetContext, controller) => OrderDetailsSheet(
      state: state,
      order: order,
      admin: admin,
      controller: controller,
    ),
  );
}

class OrderDetailsSheet extends StatelessWidget {
  const OrderDetailsSheet({
    super.key,
    required this.state,
    required this.order,
    required this.controller,
    this.admin = false,
  });

  final StoreState state;
  final Order order;
  final ScrollController controller;
  final bool admin;

  Order _currentOrder() {
    for (final item in state.orders) {
      if (item.id == order.id) {
        return item;
      }
    }
    return order;
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: state,
      builder: (context, _) {
        final current = _currentOrder();
        final theme = Theme.of(context);
        final scheme = theme.colorScheme;
        return ListView(
          controller: controller,
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: Text(
                    'تفاصيل الطلب',
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                StatusBadge(status: current.status),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              current.id,
              style: theme.textTheme.titleMedium?.copyWith(
                color: scheme.onSurfaceVariant,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 16),
            _DetailSection(
              title: 'بيانات العميل',
              children: [
                _DetailRow(
                  icon: Icons.person_outline_rounded,
                  label: 'الاسم',
                  value: current.customerName,
                ),
                _DetailRow(
                  icon: Icons.phone_outlined,
                  label: 'رقم التواصل',
                  value: current.contact,
                ),
                _DetailRow(
                  icon: Icons.credit_card_outlined,
                  label: 'طريقة الدفع',
                  value: current.paymentMethod,
                ),
                _DetailRow(
                  icon: Icons.event_outlined,
                  label: 'تاريخ الطلب',
                  value: formatDateTime(current.createdAt),
                ),
                if (current.note.trim().isNotEmpty)
                  _DetailRow(
                    icon: Icons.notes_rounded,
                    label: 'ملاحظات العميل',
                    value: current.note.trim(),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            _DetailSection(
              title: 'المنتجات (${current.units})',
              children: [
                for (var i = 0; i < current.items.length; i++) ...[
                  if (i > 0)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      child: Divider(color: scheme.outlineVariant),
                    ),
                  _OrderItemRow(item: current.items[i]),
                ],
                const SizedBox(height: 12),
                Divider(color: scheme.outlineVariant),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'الإجمالي',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        formatPrice(current.total),
                        textAlign: TextAlign.end,
                        style: theme.textTheme.titleLarge?.copyWith(
                          color: scheme.primary,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            if (admin) ...[
              const SizedBox(height: 12),
              _DetailSection(
                title: 'تحديث الحالة',
                children: [
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final status in OrderStatus.values)
                        ChoiceChip(
                          label: Text(status.label),
                          selected: current.status == status,
                          onSelected: (selected) {
                            if (!selected || current.status == status) {
                              return;
                            }
                            HapticFeedback.selectionClick();
                            state.changeOrderStatus(current.id, status);
                            showAppSnack(
                              context,
                              'تم تحديث حالة الطلب ${current.id} إلى «${status.label}»',
                            );
                          },
                        ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'سيصل تحديث الحالة إلى بوت الطلبات فوراً.',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 12),
            _DetailSection(
              title: 'سجل الطلب',
              children: [
                for (var i = 0; i < current.events.length; i++)
                  Padding(
                    padding: EdgeInsets.only(
                      bottom: i == current.events.length - 1 ? 0 : 12,
                    ),
                    child: _TimelineRow(event: current.events[i]),
                  ),
              ],
            ),
          ],
        );
      },
    );
  }
}

class _DetailSection extends StatelessWidget {
  const _DetailSection({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              title,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 12),
            ...children,
          ],
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: scheme.secondaryContainer,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, size: 19, color: scheme.onSecondaryContainer),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _OrderItemRow extends StatelessWidget {
  const _OrderItemRow({required this.item});

  final CartItem item;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 42,
              height: 42,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: item.product.color.withValues(alpha: 0.16),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Text(
                item.product.emoji,
                style: const TextStyle(fontSize: 21),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.product.name,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${item.option.label} × ${item.quantity}',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Text(
              formatPrice(item.total),
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        InfoPanel(
          icon: item.product.needsPlayerId
              ? Icons.badge_outlined
              : Icons.alternate_email_rounded,
          child: Text('${item.product.inputLabel}: ${item.customerInput}'),
        ),
      ],
    );
  }
}

class _TimelineRow extends StatelessWidget {
  const _TimelineRow({required this.event});

  final OrderEvent event;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final palette = statusPalette(context, event.status);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            color: palette.bg,
            shape: BoxShape.circle,
          ),
          child: Icon(event.status.icon, size: 17, color: palette.fg),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                event.status.label,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                event.note,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                formatShortDateTime(event.at),
                style: theme.textTheme.labelSmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
