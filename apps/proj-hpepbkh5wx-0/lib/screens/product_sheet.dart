import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models.dart';
import '../store_state.dart';
import '../utils.dart';
import '../widgets/common.dart';

class ProductSelection {
  const ProductSelection({
    required this.option,
    required this.quantity,
    required this.customerInput,
  });

  final ProductOption option;
  final int quantity;
  final String customerInput;
}

Future<void> showProductSheet(
  BuildContext context,
  StoreState state,
  Product product,
) async {
  final messengerContext = context;
  final selection = await showDetentSheet<ProductSelection>(
    context,
    builder: (sheetContext, controller) => _ProductSheet(
      product: product,
      controller: controller,
    ),
  );
  if (selection == null || !messengerContext.mounted) {
    return;
  }
  state.addToCart(
    product: product,
    option: selection.option,
    quantity: selection.quantity,
    customerInput: selection.customerInput,
  );
  HapticFeedback.mediumImpact();
  showAppSnack(
    messengerContext,
    'تمت إضافة ${product.name} إلى السلة',
  );
}

class _ProductSheet extends StatefulWidget {
  const _ProductSheet({required this.product, required this.controller});

  final Product product;
  final ScrollController controller;

  @override
  State<_ProductSheet> createState() => _ProductSheetState();
}

class _ProductSheetState extends State<_ProductSheet> {
  final TextEditingController _inputController = TextEditingController();
  int _selectedOption = 0;
  int _quantity = 1;
  String? _error;

  @override
  void dispose() {
    _inputController.dispose();
    super.dispose();
  }

  void _submit() {
    final product = widget.product;
    final input = _inputController.text.trim();
    String? error;
    if (input.isEmpty) {
      error = 'أدخل ${product.inputLabel} قبل الإضافة.';
    } else if (product.needsPlayerId) {
      if (input.length < 4 || !RegExp(r'^[A-Za-z0-9_.-]+$').hasMatch(input)) {
        error = 'يبدو المعرّف غير مكتمل. استخدم الأحرف والأرقام فقط دون مسافات.';
      }
    } else if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(input)) {
      error = 'أدخل بريداً إلكترونياً صحيحاً مثل name@example.com.';
    }
    if (error != null) {
      setState(() => _error = error);
      return;
    }
    Navigator.of(context).pop(
      ProductSelection(
        option: product.options[_selectedOption],
        quantity: _quantity,
        customerInput: input,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final product = widget.product;
    final scheme = Theme.of(context).colorScheme;
    final theme = Theme.of(context);
    final selected = product.options[_selectedOption];
    final total = selected.price * _quantity;

    return ListView(
      controller: widget.controller,
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 68,
              height: 68,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: product.color.withValues(alpha: 0.16),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(product.emoji, style: const TextStyle(fontSize: 34)),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.category.label,
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: scheme.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    product.name,
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${product.tagline} • التسليم خلال ${product.deliveryMinutes} دقيقة',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Text(
          product.description,
          style: theme.textTheme.bodyMedium?.copyWith(height: 1.6),
        ),
        const SizedBox(height: 20),
        Text(
          'اختر الفئة',
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (var i = 0; i < product.options.length; i++)
              ChoiceChip(
                label: Text(
                  '${product.options[i].label} • ${formatPrice(product.options[i].price)}',
                ),
                selected: _selectedOption == i,
                onSelected: (_) {
                  HapticFeedback.selectionClick();
                  setState(() => _selectedOption = i);
                },
              ),
          ],
        ),
        const SizedBox(height: 20),
        Text(
          product.inputLabel,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: _inputController,
          keyboardType: product.needsPlayerId
              ? TextInputType.text
              : TextInputType.emailAddress,
          textInputAction: TextInputAction.done,
          textDirection: TextDirection.ltr,
          autocorrect: false,
          onChanged: (_) {
            if (_error != null) {
              setState(() => _error = null);
            }
          },
          onSubmitted: (_) => _submit(),
          decoration: InputDecoration(
            hintText: product.inputHint,
            helperText: product.inputHelper,
            helperMaxLines: 3,
            errorText: _error,
            errorMaxLines: 3,
            prefixIcon: Icon(
              product.needsPlayerId
                  ? Icons.badge_outlined
                  : Icons.alternate_email_rounded,
            ),
          ),
        ),
        const SizedBox(height: 20),
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'الكمية',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'حتى 10 وحدات للطلب',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            QuantityStepper(
              value: _quantity,
              onChanged: (value) {
                HapticFeedback.selectionClick();
                setState(() => _quantity = value);
              },
            ),
          ],
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: scheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(18),
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  'الإجمالي',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  formatPrice(total),
                  textAlign: TextAlign.end,
                  style: theme.textTheme.titleLarge?.copyWith(
                    color: scheme.primary,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        FilledButton.icon(
          onPressed: _submit,
          icon: const Icon(Icons.add_shopping_cart_rounded),
          label: const Text('أضف إلى السلة'),
        ),
        const SizedBox(height: 12),
        InfoPanel(
          icon: Icons.verified_user_outlined,
          child: Text(
            'منتج رقمي أصلي. راجع ${product.inputLabel} قبل التأكيد لأن الطلب يُرسل إلى بوت الطلبات مباشرة.',
          ),
        ),
      ],
    );
  }
}
