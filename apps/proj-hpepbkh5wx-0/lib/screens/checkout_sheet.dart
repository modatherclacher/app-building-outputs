import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models.dart';
import '../store_state.dart';
import '../utils.dart';
import '../widgets/common.dart';

const List<String> paymentMethods = [
  'Apple Pay',
  'STC Pay',
  'مدى',
  'تحويل بنكي',
];

Future<void> startCheckoutFlow(
  BuildContext context,
  StoreState state,
) async {
  final order = await showDetentSheet<Order>(
    context,
    builder: (sheetContext, controller) => CheckoutSheet(
      state: state,
      controller: controller,
    ),
  );
  if (order == null || !context.mounted) {
    return;
  }
  state.selectTab(2);
  HapticFeedback.heavyImpact();
  final action = await _showSuccessSheet(context, order);
  if (action == _SuccessAction.store && context.mounted) {
    state.selectTab(0);
  }
}

enum _SuccessAction { orders, store }

Future<_SuccessAction?> _showSuccessSheet(
  BuildContext context,
  Order order,
) {
  final palette = statusPalette(context, OrderStatus.completed);
  final scheme = Theme.of(context).colorScheme;
  final theme = Theme.of(context);
  return showDetentSheet<_SuccessAction>(
    context,
    expanded: false,
    builder: (sheetContext, controller) {
      return ListView(
        controller: controller,
        padding: const EdgeInsets.fromLTRB(24, 4, 24, 28),
        children: [
          Center(
            child: Container(
              width: 88,
              height: 88,
              decoration: BoxDecoration(
                color: palette.bg,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.check_rounded,
                size: 48,
                color: palette.fg,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'تم استلام طلبك',
            textAlign: TextAlign.center,
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'أرسلنا تفاصيل الطلب إلى بوت الطلبات وبوت الإدارة. سنحدّث حالة الطلب هنا وفي محادثة الطلبات.',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: scheme.onSurfaceVariant,
              height: 1.55,
            ),
          ),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: scheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'رقم الطلب',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                    Text(
                      order.id,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'الإجمالي',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                    Text(
                      formatPrice(order.total),
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w900,
                        color: scheme.primary,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          FilledButton(
            onPressed: () =>
                Navigator.of(sheetContext).pop(_SuccessAction.orders),
            child: const Text('متابعة الطلب'),
          ),
          const SizedBox(height: 4),
          TextButton(
            onPressed: () =>
                Navigator.of(sheetContext).pop(_SuccessAction.store),
            child: const Text('العودة للمتجر'),
          ),
        ],
      );
    },
  );
}

class CheckoutSheet extends StatefulWidget {
  const CheckoutSheet({
    super.key,
    required this.state,
    required this.controller,
  });

  final StoreState state;
  final ScrollController controller;

  @override
  State<CheckoutSheet> createState() => _CheckoutSheetState();
}

class _CheckoutSheetState extends State<CheckoutSheet> {
  late final TextEditingController _nameController;
  late final TextEditingController _phoneController;
  final TextEditingController _noteController = TextEditingController();
  String _paymentMethod = paymentMethods.first;
  bool _submitting = false;
  String? _nameError;
  String? _phoneError;
  String? _formError;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: StoreState.currentUserName);
    _phoneController =
        TextEditingController(text: StoreState.currentUserPhone);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_submitting) {
      return;
    }
    final name = _nameController.text.trim();
    final phone = _phoneController.text.trim();
    final digits = phone.replaceAll(RegExp(r'[^0-9]'), '');
    final nameError = name.length < 2 ? 'أدخل الاسم الكامل لتأكيد الطلب.' : null;
    String? phoneError;
    if (phone.isEmpty) {
      phoneError = 'أدخل رقم الجوال للتواصل عند الحاجة.';
    } else if (!RegExp(r'^[0-9+\s-]+$').hasMatch(phone) || digits.length < 9) {
      phoneError = 'أدخل رقم جوال صحيحاً مثل 05XXXXXXXX.';
    }
    if (nameError != null || phoneError != null) {
      setState(() {
        _nameError = nameError;
        _phoneError = phoneError;
        _formError = null;
      });
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() {
      _submitting = true;
      _nameError = null;
      _phoneError = null;
      _formError = null;
    });
    HapticFeedback.mediumImpact();
    try {
      final order = await widget.state.placeOrder(
        name: name,
        phone: phone,
        paymentMethod: _paymentMethod,
        note: _noteController.text,
      );
      if (!mounted) {
        return;
      }
      HapticFeedback.heavyImpact();
      Navigator.of(context).pop(order);
    } catch (_) {
      if (!mounted) {
        return;
      }
      setState(() {
        _submitting = false;
        _formError = 'تعذر إتمام الطلب حالياً. حاول مرة أخرى بعد قليل.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    final scheme = Theme.of(context).colorScheme;
    final theme = Theme.of(context);

    return ListView(
      controller: widget.controller,
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
      children: [
        Text(
          'إتمام الطلب',
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w900,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'راجع منتجاتك واختر طريقة الدفع المناسبة.',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: scheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: scheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(18),
          ),
          child: Column(
            children: [
              for (final item in state.cart) ...[
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        '${item.product.name} - ${item.option.label} ×${item.quantity}',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      formatPrice(item.total),
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
              ],
              Divider(color: scheme.outlineVariant),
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
              const SizedBox(height: 8),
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
        ),
        const SizedBox(height: 16),
        TextField(
          controller: _nameController,
          textInputAction: TextInputAction.next,
          textCapitalization: TextCapitalization.words,
          onChanged: (_) {
            if (_nameError != null) {
              setState(() => _nameError = null);
            }
          },
          decoration: InputDecoration(
            labelText: 'الاسم الكامل',
            prefixIcon: const Icon(Icons.person_outline_rounded),
            errorText: _nameError,
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _phoneController,
          keyboardType: TextInputType.phone,
          textInputAction: TextInputAction.next,
          textDirection: TextDirection.ltr,
          onChanged: (_) {
            if (_phoneError != null) {
              setState(() => _phoneError = null);
            }
          },
          decoration: InputDecoration(
            labelText: 'رقم الجوال',
            hintText: '05XXXXXXXX',
            helperText: 'لتواصل فريق المتجر معك عند الحاجة.',
            helperMaxLines: 2,
            prefixIcon: const Icon(Icons.phone_outlined),
            errorText: _phoneError,
            errorMaxLines: 2,
          ),
        ),
        const SizedBox(height: 16),
        Text(
          'طريقة الدفع',
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final method in paymentMethods)
              ChoiceChip(
                label: Text(method),
                selected: _paymentMethod == method,
                onSelected: _submitting
                    ? null
                    : (_) {
                        HapticFeedback.selectionClick();
                        setState(() => _paymentMethod = method);
                      },
              ),
          ],
        ),
        const SizedBox(height: 16),
        TextField(
          controller: _noteController,
          maxLines: 2,
          textInputAction: TextInputAction.newline,
          decoration: const InputDecoration(
            labelText: 'ملاحظات إضافية (اختياري)',
            hintText: 'مثال: الرجاء التفعيل على نفس البريد',
            prefixIcon: Icon(Icons.notes_rounded),
          ),
        ),
        if (_formError != null) ...[
          const SizedBox(height: 12),
          InfoPanel(
            icon: Icons.error_outline_rounded,
            isError: true,
            child: Text(_formError!),
          ),
        ],
        const SizedBox(height: 18),
        if (_submitting) ...[
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: const LinearProgressIndicator(minHeight: 6),
          ),
          const SizedBox(height: 8),
          Text(
            'جارٍ تأكيد الطلب وإرساله إلى بوت الطلبات...',
            style: theme.textTheme.bodySmall?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 10),
        ],
        FilledButton.icon(
          onPressed: _submitting ? null : _submit,
          icon: _submitting
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2.2),
                )
              : const Icon(Icons.lock_outline_rounded),
          label: Text(_submitting ? 'جارٍ تأكيد الطلب...' : 'تأكيد الطلب'),
        ),
        const SizedBox(height: 8),
        Text(
          'سيتم إرسال تفاصيل الطلب إلى بوت الطلبات وبوت الإدارة لمتابعته.',
          textAlign: TextAlign.center,
          style: theme.textTheme.bodySmall?.copyWith(
            color: scheme.onSurfaceVariant,
            height: 1.4,
          ),
        ),
      ],
    );
  }
}
