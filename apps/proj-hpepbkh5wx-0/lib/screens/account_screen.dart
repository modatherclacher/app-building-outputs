import 'package:flutter/material.dart';

import '../store_state.dart';
import '../utils.dart';
import '../widgets/common.dart';
import 'admin_screen.dart';
import 'checkout_sheet.dart';

class AccountScreen extends StatelessWidget {
  const AccountScreen({super.key, required this.state});

  final StoreState state;

  Future<void> _showInfoSheet(
    BuildContext context, {
    required String title,
    required IconData icon,
    required List<Widget> children,
  }) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return showDetentSheet<void>(
      context,
      expanded: false,
      builder: (sheetContext, controller) {
        return ListView(
          controller: controller,
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
          children: [
            Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: scheme.secondaryContainer,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Icon(
                    icon,
                    color: scheme.onSecondaryContainer,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    title,
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            ...children,
          ],
        );
      },
    );
  }

  void _showPayments(BuildContext context) {
    _showInfoSheet(
      context,
      title: 'طرق الدفع',
      icon: Icons.credit_card_outlined,
      children: [
        Text(
          'يمكنك اختيار طريقة الدفع المناسبة لك عند إتمام الطلب:',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(height: 1.5),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final method in paymentMethods)
              Chip(label: Text(method)),
          ],
        ),
        const SizedBox(height: 16),
        const InfoPanel(
          icon: Icons.info_outline_rounded,
          child: Text(
            'هذه نسخة تجريبية محلية، ولا تتم أي عملية خصم فعلية على وسيلة الدفع المختارة.',
          ),
        ),
      ],
    );
  }

  void _showRefundPolicy(BuildContext context) {
    final theme = Theme.of(context);
    _showInfoSheet(
      context,
      title: 'سياسة الاستبدال',
      icon: Icons.policy_outlined,
      children: [
        Text(
          'نحرص على وصول منتجك الرقمي بشكل صحيح، وهذه أهم النقاط:',
          style: theme.textTheme.bodyMedium?.copyWith(height: 1.5),
        ),
        const SizedBox(height: 12),
        const InfoPanel(
          icon: Icons.badge_outlined,
          child: Text(
            'تأكد من صحة معرّف اللاعب أو البريد الإلكتروني قبل تأكيد الطلب. الطلبات المنفذة ببيانات خاطئة لا يمكن استرجاعها.',
          ),
        ),
        const SizedBox(height: 10),
        const InfoPanel(
          icon: Icons.card_giftcard_outlined,
          child: Text(
            'أكواد البطاقات الرقمية غير قابلة للاستبدال بعد إرسالها، إلا إذا كان الرمز غير صالح.',
          ),
        ),
        const SizedBox(height: 10),
        const InfoPanel(
          icon: Icons.support_agent_rounded,
          child: Text(
            'لأي مشكلة في التسليم تواصل مع الدعم خلال 24 ساعة من وقت الطلب مع ذكر رقم الطلب.',
          ),
        ),
      ],
    );
  }

  void _showSupport(BuildContext context) {
    final theme = Theme.of(context);
    _showInfoSheet(
      context,
      title: 'تواصل معنا',
      icon: Icons.support_agent_rounded,
      children: [
        Text(
          'فريق المتجر جاهز لمساعدتك في الطلبات والمنتجات الرقمية.',
          style: theme.textTheme.bodyMedium?.copyWith(height: 1.5),
        ),
        const SizedBox(height: 14),
        const InfoPanel(
          icon: Icons.send_rounded,
          child: Text('حساب الدعم على تيليجرام: @DigitalStoreCare'),
        ),
        const SizedBox(height: 10),
        const InfoPanel(
          icon: Icons.schedule_rounded,
          child: Text('أوقات العمل: يومياً من 9 صباحاً حتى 11 مساءً.'),
        ),
        const SizedBox(height: 10),
        const InfoPanel(
          icon: Icons.bolt_rounded,
          child: Text('متوسط زمن الرد خلال 15 دقيقة في أوقات العمل.'),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final theme = Theme.of(context);
    return CustomScrollView(
      primary: false,
      slivers: [
        const SliverAppBar.large(title: Text('حسابي')),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
          sliver: SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 30,
                          backgroundColor: scheme.primary,
                          child: Text(
                            'س',
                            style: theme.textTheme.headlineSmall?.copyWith(
                              color: scheme.onPrimary,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                StoreState.currentUserName,
                                style: theme.textTheme.titleLarge?.copyWith(
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                StoreState.currentUserPhone,
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: scheme.onSurfaceVariant,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: scheme.tertiaryContainer,
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Text(
                                  'عميل مميز',
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: scheme.onTertiaryContainer,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final width = constraints.maxWidth;
                    final columns = width >= 300 ? 3 : 2;
                    final itemWidth =
                        (width - (columns - 1) * 8) / columns;
                    return Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        _MiniStat(
                          width: itemWidth,
                          label: 'الطلبات',
                          value: '${state.myOrders.length}',
                          icon: Icons.receipt_long_outlined,
                        ),
                        _MiniStat(
                          width: itemWidth,
                          label: 'المكتملة',
                          value: '${state.myCompletedCount}',
                          icon: Icons.task_alt_rounded,
                        ),
                        _MiniStat(
                          width: itemWidth,
                          label: 'المشتريات',
                          value: formatPrice(state.myCompletedSpent),
                          icon: Icons.payments_outlined,
                        ),
                      ],
                    );
                  },
                ),
                const SizedBox(height: 24),
                const SectionTitle(title: 'إدارة المتجر'),
                const SizedBox(height: 8),
                Card(
                  child: _ActionTile(
                    icon: Icons.admin_panel_settings_outlined,
                    title: 'لوحة التحكم',
                    subtitle:
                        'الطلبات والمنتجات والبوتان والإحصائيات في مكان واحد.',
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => AdminScreen(state: state),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 24),
                const SectionTitle(title: 'المزيد'),
                const SizedBox(height: 8),
                Card(
                  child: Column(
                    children: [
                      _ActionTile(
                        icon: Icons.credit_card_outlined,
                        title: 'طرق الدفع',
                        subtitle: 'Apple Pay، STC Pay، مدى، وتحويل بنكي.',
                        onTap: () => _showPayments(context),
                      ),
                      Divider(
                        height: 1,
                        indent: 16,
                        endIndent: 16,
                        color: scheme.outlineVariant.withValues(alpha: 0.6),
                      ),
                      _ActionTile(
                        icon: Icons.policy_outlined,
                        title: 'سياسة الاستبدال',
                        subtitle: 'شروط استبدال المنتجات الرقمية والأكواد.',
                        onTap: () => _showRefundPolicy(context),
                      ),
                      Divider(
                        height: 1,
                        indent: 16,
                        endIndent: 16,
                        color: scheme.outlineVariant.withValues(alpha: 0.6),
                      ),
                      _ActionTile(
                        icon: Icons.support_agent_rounded,
                        title: 'تواصل معنا',
                        subtitle: 'دعم عبر تيليجرام يومياً من 9 صباحاً حتى 11 مساءً.',
                        onTap: () => _showSupport(context),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                Center(
                  child: Text(
                    'متجر الخدمات الرقمية • الإصدار 1.0.0',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _MiniStat extends StatelessWidget {
  const _MiniStat({
    required this.width,
    required this.label,
    required this.value,
    required this.icon,
  });

  final double width;
  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      width: width,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: scheme.outlineVariant.withValues(alpha: 0.55),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: scheme.primary),
          const SizedBox(height: 6),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerStart,
            child: Text(
              value,
              maxLines: 1,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodySmall?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _ActionTile extends StatelessWidget {
  const _ActionTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: scheme.secondaryContainer,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(icon, color: scheme.onSecondaryContainer),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Icon(
              Icons.arrow_forward_rounded,
              size: 20,
              color: scheme.onSurfaceVariant,
            ),
          ],
        ),
      ),
    );
  }
}
