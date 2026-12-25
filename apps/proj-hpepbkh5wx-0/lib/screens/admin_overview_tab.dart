import 'package:flutter/material.dart';

import '../models.dart';
import '../store_state.dart';
import '../utils.dart';
import '../widgets/common.dart';
import '../widgets/order_details_sheet.dart';

class AdminOverviewTab extends StatelessWidget {
  const AdminOverviewTab({super.key, required this.state});

  final StoreState state;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final theme = Theme.of(context);
    final pending = statusPalette(context, OrderStatus.pending);
    final processing = statusPalette(context, OrderStatus.processing);
    final completed = statusPalette(context, OrderStatus.completed);
    final cancelled = statusPalette(context, OrderStatus.cancelled);
    final recentOrders = state.orders.take(3).toList(growable: false);
    final topProducts = [...state.products]
      ..sort((a, b) => b.sold.compareTo(a.sold));
    final stats = [
      _StatData(
        label: 'إجمالي الطلبات',
        value: '${state.orders.length}',
        icon: Icons.receipt_long_outlined,
        color: scheme.primary,
      ),
      _StatData(
        label: 'قيد المراجعة',
        value: '${state.countByStatus(OrderStatus.pending)}',
        icon: Icons.hourglass_top_rounded,
        color: pending.fg,
      ),
      _StatData(
        label: 'قيد التنفيذ',
        value: '${state.countByStatus(OrderStatus.processing)}',
        icon: Icons.autorenew_rounded,
        color: processing.fg,
      ),
      _StatData(
        label: 'طلبات مكتملة',
        value: '${state.countByStatus(OrderStatus.completed)}',
        icon: Icons.task_alt_rounded,
        color: completed.fg,
      ),
      _StatData(
        label: 'طلبات ملغاة',
        value: '${state.countByStatus(OrderStatus.cancelled)}',
        icon: Icons.cancel_outlined,
        color: cancelled.fg,
      ),
      _StatData(
        label: 'إيرادات مكتملة',
        value: formatPrice(state.completedRevenue),
        icon: Icons.payments_outlined,
        color: scheme.primary,
      ),
      _StatData(
        label: 'متوسط قيمة الطلب',
        value: formatPrice(state.averageOrderValue),
        icon: Icons.analytics_outlined,
        color: scheme.tertiary,
      ),
      _StatData(
        label: 'منتجات متاحة',
        value: '${state.activeProductsCount} من ${state.products.length}',
        icon: Icons.inventory_2_outlined,
        color: scheme.secondary,
      ),
    ];

    return ListView(
      primary: false,
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: scheme.primaryContainer,
            borderRadius: BorderRadius.circular(22),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'نظرة سريعة على المتجر',
                      style: theme.textTheme.titleLarge?.copyWith(
                        color: scheme.onPrimaryContainer,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'تابع الطلبات والمنتجات والبوتين، وأدر كل شيء من مكان واحد.',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: scheme.onPrimaryContainer.withValues(alpha: 0.85),
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Icon(
                Icons.storefront_rounded,
                size: 46,
                color: scheme.onPrimaryContainer.withValues(alpha: 0.75),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        LayoutBuilder(
          builder: (context, constraints) {
            final itemWidth = (constraints.maxWidth - 12) / 2;
            return Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                for (final stat in stats)
                  _StatCard(width: itemWidth, data: stat),
              ],
            );
          },
        ),
        const SizedBox(height: 24),
        SectionTitle(
          title: 'أحدث الطلبات',
          actionLabel: 'عرض الكل',
          onAction: () => DefaultTabController.of(context).animateTo(1),
        ),
        const SizedBox(height: 8),
        if (recentOrders.isEmpty)
          const EmptyState(
            icon: Icons.receipt_long_outlined,
            title: 'لا توجد طلبات بعد',
            message: 'ستظهر الطلبات الجديدة هنا فور وصولها من العملاء.',
          )
        else
          for (var i = 0; i < recentOrders.length; i++)
            Padding(
              padding: EdgeInsets.only(
                bottom: i == recentOrders.length - 1 ? 0 : 12,
              ),
              child: _RecentOrderCard(
                order: recentOrders[i],
                onTap: () => showOrderDetailsSheet(
                  context,
                  state,
                  recentOrders[i],
                  admin: true,
                ),
              ),
            ),
        const SizedBox(height: 24),
        const SectionTitle(title: 'المنتجات الأكثر مبيعاً'),
        const SizedBox(height: 8),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                for (var i = 0; i < topProducts.take(3).length; i++) ...[
                  if (i > 0)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      child: Divider(color: scheme.outlineVariant),
                    ),
                  _TopProductRow(product: topProducts[i]),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _StatData {
  const _StatData({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color color;
}

class _StatCard extends StatelessWidget {
  const _StatCard({required this.width, required this.data});

  final double width;
  final _StatData data;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      width: width,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: scheme.outlineVariant.withValues(alpha: 0.55),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: data.color.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(data.icon, size: 19, color: data.color),
          ),
          const SizedBox(height: 10),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerStart,
            child: Text(
              data.value,
              maxLines: 1,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            data.label,
            style: theme.textTheme.bodySmall?.copyWith(
              color: scheme.onSurfaceVariant,
              height: 1.35,
            ),
          ),
        ],
      ),
    );
  }
}

class _RecentOrderCard extends StatelessWidget {
  const _RecentOrderCard({required this.order, required this.onTap});

  final Order order;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final palette = statusPalette(context, order.status);
    return Card(
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: palette.bg,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(order.status.icon, size: 21, color: palette.fg),
              ),
              const SizedBox(width: 12),
              Expanded(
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
                    const SizedBox(height: 6),
                    Text(
                      '${order.customerName} • ${order.units} منتج',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 8,
                      runSpacing: 4,
                      children: [
                        Text(
                          formatShortDateTime(order.createdAt),
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                        Text(
                          formatPrice(order.total),
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: scheme.primary,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ],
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

class _TopProductRow extends StatelessWidget {
  const _TopProductRow({required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Row(
      children: [
        Container(
          width: 40,
          height: 40,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: product.color.withValues(alpha: 0.16),
            borderRadius: BorderRadius.circular(13),
          ),
          child: Text(product.emoji, style: const TextStyle(fontSize: 20)),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                product.name,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                '${formatNumber(product.sold)} عملية بيع • ${product.isActive ? 'متاح' : 'متوقف مؤقتاً'}',
                style: theme.textTheme.bodySmall?.copyWith(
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
