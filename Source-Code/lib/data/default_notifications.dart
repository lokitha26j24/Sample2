import '../models/app_notification.dart';

class DefaultNotifications {
  DefaultNotifications._();

  static final List<AppNotification> items = <AppNotification>[
    AppNotification(
      id: 'notif_1',
      title: 'Application Confirmed',
      message: 'Your demo application submission is saved locally. Track it with your SRV reference number.',
      createdAt: DateTime.utc(2026, 12, 28, 10, 0),
    ),
    AppNotification(
      id: 'notif_2',
      title: 'Welfare Scheme Reminder',
      message: 'Check eligibility and required documents before applying for the Student Grant Application.',
      createdAt: DateTime.utc(2026, 12, 27, 15, 30),
      isRead: true,
    ),
  ];
}
