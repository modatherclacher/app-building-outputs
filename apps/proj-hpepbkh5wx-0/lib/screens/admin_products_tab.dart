import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models.dart';
import '../store_state.dart';
import '../utils.dart';
import '../widgets/common.dart';

class AdminProductsTab extends StatelessWidget {
  const AdminProductsTab({super.key, required this.state});

  final StoreState state;

  Future<void> _editPrices(BuildContext context, Product product) async {
    final prices = await showDetentSheet<Map<String, double>>(
      context,
      builder: (sheetContext, controller) => _PriceEditSheet(
        product: product,
        controller: controller,
      ),
    );
    if (prices == null || !context.mounted) {
      return;
    }
    state.updateProductPrices(product.id, prices);
    HapticFeedback.mediumImpact();
    showAppSnack(context, 'تم تحديث أسعار ${product.name}');
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final products = state.products;
    return ListView(
      primary: false,
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
      children: [
        Text(
          'المنتجات',
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w900,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'أوقف أي منتج مؤقتاً أو عدّل أسعار الفئات. المنتجات المتوقفة لا تظهر للعملاء في المتجر.',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: scheme.onSurfaceVariant,
            height: 1.5,
          ),
        ),
        const SizedBox(height: 16),
        for (var i = 0; i < products.length; i++)
          Padding(
            padding: EdgeInsets.only(bottom: i == products.length - 1 ? 0 : 12),
            child: _AdminProductCard(
              product: products[i],
              onToggle: (value) {
                HapticFeedback.selectionClick();
                state.toggleProductActive(products[i].id, value);
                showAppSnack(
                  context,
                  value
                      ? 'تم تفعيل ${products[i].name} في المتجر'
                      : 'تم إيقاف ${products[i].name} مؤقتاً',
                );
              },
              onEditPrices: () => _editPrices(context, products[i]),
            ),
          ),
      ],
    );
  }
}

class _AdminProductCard extends StatelessWidget {
  const _AdminProductCard({
    required this.product,
    required this.onToggle,
    required this.onEditPrices,
  });

  final Product product;
  final ValueChanged<bool> onToggle;
  final VoidCallback onEditPrices;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final activeColor = statusPalette(context, OrderStatus.completed).fg;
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
                  width: 46,
                  height: 46,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: product.color.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: Text(
                    product.emoji,
                    style: const TextStyle(fontSize: 23),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        product.name,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${product.category.label} • ${formatNumber(product.sold)} عملية بيع',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 4),
                Semantics(
                  label: 'إتاحة ${product.name}',
                  child: Switch(
                    value: product.isActive,
                    onChanged: onToggle,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 12,
              runSpacing: 6,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      product.isActive
                          ? Icons.check_circle_rounded
                          : Icons.pause_circle_outline_rounded,
                      size: 16,
                      color: product.isActive
                          ? activeColor
                          : scheme.onSurfaceVariant,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      product.isActive ? 'متاح للبيع' : 'متوقف مؤقتاً',
                      style: theme.textTheme.bodySmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: product.isActive
                            ? activeColor
                            : scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
                Text(
                  'من ${formatPrice(product.minPrice)} إلى ${formatPrice(product.maxPrice)}',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: OutlinedButton.icon(
                onPressed: onEditPrices,
                icon: const Icon(Icons.edit_outlined, size: 18),
                label: const Text('تعديل الأسعار'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PriceEditSheet extends StatefulWidget {
  const _PriceEditSheet({required this.product, required this.controller});

  final Product product;
  final ScrollController controller;

  @override
  State<_PriceEditSheet> createState() => _PriceEditSheetState();
}

class _PriceEditSheetState extends State<_PriceEditSheet> {
  late final Map<String, TextEditingController> _controllers;
  String? _error;

  @override
  void initState() {
    super.initState();
    _controllers = {
      for (final option in widget.product.options)
        option.id: TextEditingController(
          text: option.price == option.price.roundToDouble()
              ? option.price.round().toString()
              : option.price.toString(),
        ),
    };
  }

  @override
  void dispose() {
    for (final controller in _controllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  void _save() {
    final prices = <String, double>{};
    String? error;
    for (final option in widget.product.options) {
      final raw = _controllers[option.id]!.text.trim().replaceAll(',', '.');
      final value = double.tryParse(raw);
      if (value == null || value <= 0 || value > 100000) {
        error = 'أدخل سعراً صحيحاً أكبر من صفر لكل فئة.';
        break;
      }
      prices[option.id] = value;
    }
    if (error != null) {
      setState(() => _error = error);
      return;
    }
    Navigator.of(context).pop(prices);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final product = widget.product;
    return ListView(
      controller: widget.controller,
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
      children: [
        Text(
          'تعديل الأسعار',
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w900,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          '${product.name} • حدّد سعر كل فئة بالريال السعودي.',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: scheme.onSurfaceVariant,
            height: 1.45,
          ),
        ),
        const SizedBox(height: 16),
        for (var i = 0; i < product.options.length; i++) ...[
          if (i > 0) const SizedBox(height: 14),
          Text(
            product.options[i].label,
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 6),
          TextField(
            controller: _controllers[product.options[i].id],
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            textDirection: TextDirection.ltr,
            textInputAction: TextInputAction.next,
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
            ],
            onChanged: (_) {
              if (_error != null) {
                setState(() => _error = null);
              }
            },
            decoration: const InputDecoration(
              labelText: 'السعر بالريال',
              suffixText: 'ر.س',
              prefixIcon: Icon(Icons.sell_outlined),
            ),
          ),
        ],
        if (_error != null) ...[
          const SizedBox(height: 12),
          InfoPanel(
            icon: Icons.error_outline_rounded,
            isError: true,
            child: Text(_error!),
          ),
        ],
        const SizedBox(height: 18),
        FilledButton.icon(
          onPressed: _save,
          icon: const Icon(Icons.save_outlined),
          label: const Text('حفظ الأسعار'),
        ),
      ],
    );
  }
}
