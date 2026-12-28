import 'package:flutter/material.dart';

import '../data/default_notifications.dart';
import '../models/app_notification.dart';
import '../theme/app_colors.dart';
import '../widgets/responsive_container.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key, this.initialNotifications});

  final List<AppNotification>? initialNotifications;

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  late List<AppNotification> _notifications;

  @override
  void initState() {
    super.initState();
    _notifications = List<AppNotification>.from(
      widget.initialNotifications ?? DefaultNotifications.items,
    );
  }

  void _markAllRead() {
    setState(() {
      _notifications = _notifications
          .map((AppNotification n) => n.copyWith(isRead: true))
          .toList();
    });
  }

  String _formatDate(DateTime dt) {
    final y = dt.year.toString().padLeft(4, '0');
    final m = dt.month.toString().padLeft(2, '0');
    final d = dt.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final hasUnread = _notifications.any((AppNotification n) => !n.isRead);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
        actions: [
          if (hasUnread)
            TextButton(
              onPressed: _markAllRead,
              child: const Text(
                'Mark all read',
                style: TextStyle(color: Colors.white),
              ),
            ),
        ],
      ),
      body: SafeArea(
        child: _notifications.isEmpty
            ? ResponsiveContainer(
                maxWidth: 540,
                child: Center(
                  child: Text(
                    'No notifications right now.',
                    style: theme.textTheme.bodyLarge,
                  ),
                ),
              )
            : SingleChildScrollView(
                child: ResponsiveContainer(
                  maxWidth: 720,
                  child: ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: _notifications.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (BuildContext context, int index) {
                      final notif = _notifications[index];
                      return Card(
                        child: ListTile(
                          leading: Icon(
                            notif.isRead
                                ? Icons.notifications_none_rounded
                                : Icons.notifications_active_rounded,
                            color: notif.isRead
                                ? AppColors.textSecondary
                                : AppColors.primary,
                          ),
                          title: Text(
                            notif.title,
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: notif.isRead
                                  ? FontWeight.w500
                                  : FontWeight.w700,
                            ),
                          ),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const SizedBox(height: 4),
                              Text(
                                notif.message,
                                style: theme.textTheme.bodyMedium,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                _formatDate(notif.createdAt),
                                style: theme.textTheme.bodySmall,
                              ),
                            ],
                          ),
                          isThreeLine: true,
                        ),
                      );
                    },
                  ),
                ),
              ),
      ),
    );
  }
}
