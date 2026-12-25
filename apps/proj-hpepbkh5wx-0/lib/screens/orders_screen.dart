import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models.dart';
import '../store_state.dart';
import '../utils.dart';
import '../widgets/common.dart';
import '../widgets/order_details_sheet.dart';

class OrdersScreen extends StatefulWidget {
  const OrdersScreen({super.key, required this.state});

  final StoreState state;

  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen> {
  OrderStatus? _filter;

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    final myOrders = state.myOrders;
    final filtered = _filter == null
        ? myOrders
        : myOrders.where((order) => order.status == _filter).toList();

    return CustomScrollView(
      primary: false,
      slivers: [
        const SliverAppBar.large(title: Text('طلباتي')),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
          sliver: SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'تابع حالة طلباتك وتفاصيل التسليم من مكان واحد.',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                ),
                if (myOrders.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      ChoiceChip(
                        label: const Text('الكل'),
                        selected: _filter == null,
                        onSelected: (_) {
                          HapticFeedback.selectionClick();
                          setState(() => _filter = null);
                        },
                      ),
                      for (final status in OrderStatus.values)
                        ChoiceChip(
                          label: Text(status.label),
                          selected: _filter == status,
                          onSelected: (_) {
                            HapticFeedback.selectionClick();
                            setState(() => _filter = status);
                          },
                        ),
                    ],
                  ),
                ],
                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
        if (myOrders.isEmpty)
          SliverToBoxAdapter(
            child: EmptyState(
              icon: Icons.receipt_long_outlined,
              title: 'لا توجد طلبات بعد',
              message:
                  'عندما تؤكد أول طلب لك سيظهر هنا مع حالته وتفاصيله أولاً بأول.',
              actionLabel: 'تصفح المتجر',
              onAction: () => state.selectTab(0),
            ),
          )
        else if (filtered.isEmpty)
          SliverToBoxAdapter(
            child: EmptyState(
              icon: Icons.filter_alt_off_outlined,
              title: 'لا توجد طلبات بهذه الحالة',
              message:
                  'جرّب اختيار حالة أخرى أو اعرض جميع الطلبات لمتابعة طلباتك.',
              actionLabel: 'عرض جميع الطلبات',
              onAction: () => setState(() => _filter = null),
            ),
          )
        else
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 28),
            sliver: SliverList.builder(
              itemCount: filtered.length,
              itemBuilder: (context, index) {
                final order = filtered[index];
                return Padding(
                  padding: EdgeInsets.only(
                    bottom: index == filtered.length - 1 ? 0 : 12,
                  ),
                  child: _CustomerOrderCard(
                    order: order,
                    onTap: () => showOrderDetailsSheet(
                      context,
                      state,
                      order,
                    ),
                  ),
                );
              },
            ),
          ),
      ],
    );
  }
}

class _CustomerOrderCard extends StatelessWidget {
  const _CustomerOrderCard({required this.order, required this.onTap});

  final Order order;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final theme = Theme.of(context);
    return Card(
      child: InkWell(
        onTap: onTap,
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
              const SizedBox(height: 10),
              Text(
                order.itemsSummary,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                  height: 1.45,
                ),
              ),
              const SizedBox(height: 12),
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Icon(
                    Icons.event_outlined,
                    size: 16,
                    color: scheme.onSurfaceVariant,
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      '${formatDate(order.createdAt)} • ${formatTime(order.createdAt)}',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    formatPrice(order.total),
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: scheme.primary,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'عرض التفاصيل',
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: scheme.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(width: 2),
                    Icon(
                      Icons.chevron_left_rounded,
                      size: 20,
                      color: scheme.primary,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
