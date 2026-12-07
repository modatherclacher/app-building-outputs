import 'package:flutter/material.dart';

import '../state.dart';
import '../utils.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = BankScope.of(context);
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        title: const Text('الإشعارات'),
        actions: [
          TextButton(
            onPressed:
                state.unreadCount == 0 ? null : state.markAllNotificationsRead,
            child: const Text('تعليم الكل كمقروء'),
          ),
        ],
      ),
      body: state.notifications.isEmpty
          ? const Center(child: Text('لا توجد إشعارات'))
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: state.notifications.length,
              itemBuilder: (context, index) {
                final notification = state.notifications[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  color: notification.read
                      ? null
                      : scheme.primaryContainer.withValues(alpha: 0.4),
                  child: ListTile(
                    leading: Icon(
                      notification.read
                          ? Icons.notifications_none
                          : Icons.notifications_active,
                      color: scheme.primary,
                    ),
                    title: Text(
                      notification.title,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text(
                      '${notification.body}\n'
                      '${dateLabel(notification.time)} • ${timeLabel(notification.time)}',
                    ),
                    isThreeLine: true,
                  ),
                );
              },
            ),
    );
  }
}
