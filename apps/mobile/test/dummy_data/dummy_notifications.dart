import 'package:dayflow/models/app_notification.dart';

/// Dummy unread alerts.
abstract final class DummyNotifications {
  static List<AppNotification> build(DateTime now) {
    DateTime ago(int hours) => now.subtract(Duration(hours: hours));
    return [
      AppNotification(
        id: 'x1',
        type: NotificationType.reminder,
        title: 'Lunch Time',
        message: 'Step away from the desk and eat a proper meal.',
        createdAt: ago(2),
      ),
      AppNotification(
        id: 'x2',
        type: NotificationType.reminder,
        title: 'Morning Workout',
        message: "Complete today's training session.",
        createdAt: ago(7),
      ),
      AppNotification(
        id: 'x3',
        type: NotificationType.task,
        title: 'Task due soon',
        message: 'Reply to client emails is due at 9:00 PM.',
        createdAt: ago(1),
      ),
    ];
  }
}
