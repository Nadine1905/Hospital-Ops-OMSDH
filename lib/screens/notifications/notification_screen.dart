import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:hospital_ops_mobile/models/notification_model.dart';
import 'package:hospital_ops_mobile/providers/notification_provider.dart';
import 'package:hospital_ops_mobile/theme/app_theme.dart';

class NotificationScreen extends StatelessWidget {
  const NotificationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => NotificationProvider(),
      child: const _NotificationView(),
    );
  }
}

class _NotificationView extends StatelessWidget {
  const _NotificationView();

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<NotificationProvider>();
    return Scaffold(
      body: Container(
        decoration: AppTheme.pageBackgroundDecoration,
        child: ListView.builder(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          itemCount: provider.notifications.length,
          itemBuilder: (context, index) {
            final notification = provider.notifications[index];
            return _notificationCard(context, notification, provider);
          },
        ),
      ),
    );
  }

  Widget _notificationCard(BuildContext context, AppNotificationModel notification, NotificationProvider provider) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        dense: true,
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        leading: CircleAvatar(radius: 22, child: Icon(notification.isRead ? Icons.notifications_outlined : Icons.notifications_active)),
        title: Text(notification.title, style: Theme.of(context).textTheme.titleMedium),
        subtitle: Text(notification.message, style: Theme.of(context).textTheme.bodyMedium),
        trailing: notification.isRead
            ? TextButton(onPressed: () => provider.markAsUnread(notification.notificationId), child: const Text('Mark Unread'))
            : TextButton(onPressed: () => provider.markAsRead(notification.notificationId), child: const Text('Mark Read')),
      ),
    );
  }
}
