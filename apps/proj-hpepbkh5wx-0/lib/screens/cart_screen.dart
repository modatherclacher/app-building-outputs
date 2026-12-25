import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models.dart';
import '../store_state.dart';
import '../utils.dart';
import '../widgets/common.dart';
import 'checkout_sheet.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key, required this.state});

  final StoreState state;

  Future<void> _confirmClear(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          icon: const Icon(Icons.delete_sweep_outlined),
          title: const Text('إفراغ السلة؟'),
          content: const Text(
            'ستتم إزالة جميع المنتجات من السلة، ويمكنك إضافتها مرة أخرى في أي وقت.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('إلغاء'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('إفراغ السلة'),
            ),
          ],
        );
      },
    );
    if (confirmed == true && context.mounted) {
      state.clearCart();
      showAppSnack(context, 'تم إفراغ السلة');
    }
  }

  @override
  Widget build(BuildContext context) {
    final cart = state.cart;
    if (cart.isEmpty) {
      return CustomScrollView(
        primary: false,
        slivers: [
          const SliverAppBar.large(title: Text('السلة')),
          SliverFillRemaining(
            hasScrollBody: false,
            child: EmptyState(
              icon: Icons.shopping_bag_outlined,
              title: 'سلتك فارغة',
              message:
                  'أضف شحنة لعبة أو بطاقة رقمية أو اشتراكاً وابدأ التسوق من المتجر.',
              actionLabel: 'تصفح المتجر',
              onAction: () => state.selectTab(0),
            ),
          ),
        ],
      );
    }

    return CustomScrollView(
      primary: false,
      slivers: [
        const SliverAppBar.large(title: Text('السلة')),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
          sliver: SliverList.builder(
            itemCount: cart.length,
            itemBuilder: (context, index) {
              final item = cart[index];
              return Padding(
                padding: EdgeInsets.only(bottom: index == cart.length - 1 ? 0 : 12),
                child: _CartItemCard(
                  item: item,
                  state: state,
                  onRemove: () {
                    HapticFeedback.selectionClick();
                    state.removeFromCart(item.key);
                    showAppSnack(context, 'تمت إزالة ${item.product.name} من السلة');
                  },
                ),
              );
            },
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
          sliver: SliverToBoxAdapter(
            child: _CartSummary(
              state: state,
              onClear: () => _confirmClear(context),
              onCheckout: () => startCheckoutFlow(context, state),
            ),
          ),
        ),
      ],
    );
  }
}

class _CartItemCard extends StatelessWidget {
  const _CartItemCard({
    required this.item,
    required this.state,
    required this.onRemove,
  });

  final CartItem item;
  final StoreState state;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 50,
                  height: 50,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: item.product.color.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(
                    item.product.emoji,
                    style: const TextStyle(fontSize: 25),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.product.name,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        item.option.label,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: onRemove,
                  tooltip: 'إزالة من السلة',
                  icon: const Icon(Icons.delete_outline_rounded),
                  color: scheme.error,
                ),
              ],
            ),
            const SizedBox(height: 10),
            InfoPanel(
              icon: item.product.needsPlayerId
                  ? Icons.badge_outlined
                  : Icons.alternate_email_rounded,
              child: Text(
                '${item.product.inputLabel}: ${item.customerInput}',
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                QuantityStepper(
                  value: item.quantity,
                  onChanged: (value) {
                    HapticFeedback.selectionClick();
                    state.updateCartQuantity(item.key, value);
                  },
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    formatPrice(item.total),
                    textAlign: TextAlign.end,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w900,
                      color: scheme.primary,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _CartSummary extends StatelessWidget {
  const _CartSummary({
    required this.state,
    required this.onClear,
    required this.onCheckout,
  });

  final StoreState state;
  final VoidCallback onClear;
  final VoidCallback onCheckout;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final theme = Theme.of(context);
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
                    'المجموع الفرعي',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  formatPrice(state.cartTotal),
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: Text(
                    'التوصيل الرقمي',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ),
                Text(
                  'مجاني',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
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
                    formatPrice(state.cartTotal),
                    textAlign: TextAlign.end,
                    style: theme.textTheme.headlineSmall?.copyWith(
                      color: scheme.primary,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: onCheckout,
              icon: const Icon(Icons.lock_outline_rounded),
              label: const Text('إتمام الطلب'),
            ),
            const SizedBox(height: 4),
            Center(
              child: TextButton.icon(
                onPressed: onClear,
                style: TextButton.styleFrom(foregroundColor: scheme.error),
                icon: const Icon(Icons.delete_sweep_outlined),
                label: const Text('إفراغ السلة'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
