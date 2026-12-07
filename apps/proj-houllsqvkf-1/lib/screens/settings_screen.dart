import 'package:flutter/material.dart';

import '../state.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = BankScope.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('الإعدادات والأمان')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _header(context, 'الأمان'),
          SwitchListTile(
            secondary: const Icon(Icons.fingerprint),
            title: const Text('القياسات الحيوية'),
            subtitle: const Text('استخدام البصمة أو التعرف على الوجه لتأكيد العمليات'),
            value: state.biometricsEnabled,
            onChanged: state.setBiometricsEnabled,
          ),
          SwitchListTile(
            secondary: const Icon(Icons.visibility_off_outlined),
            title: const Text('إخفاء الأرصدة'),
            subtitle: const Text('إخفاء الأرصدة في الشاشة الرئيسية'),
            value: state.hideBalances,
            onChanged: state.setHideBalances,
          ),
          _header(context, 'التنبيهات'),
          SwitchListTile(
            secondary: const Icon(Icons.notifications_outlined),
            title: const Text('تفعيل الإشعارات'),
            subtitle: const Text('استقبال تنبيهات العمليات والفواتير'),
            value: state.notificationsEnabled,
            onChanged: state.setNotificationsEnabled,
          ),
          _header(context, 'عام'),
          const ListTile(
            leading: Icon(Icons.payments_outlined),
            title: Text('العملة'),
            trailing: Text('ريال سعودي (ر.س)'),
          ),
          ListTile(
            leading: const Icon(Icons.info_outline),
            title: const Text('عن التطبيق'),
            trailing: const Text('1.0.0'),
            onTap: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('نسخة تجريبية للعرض فقط'),
                  behavior: SnackBarBehavior.floating,
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _header(BuildContext context, String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 16, 4, 8),
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleSmall?.copyWith(
              color: Theme.of(context).colorScheme.primary,
              fontWeight: FontWeight.bold,
            ),
      ),
    );
  }
}
