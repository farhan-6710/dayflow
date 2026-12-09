import 'package:dayflow/models/app_notification.dart';

/// Dummy unread alerts for the workspace and the client portal.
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
      AppNotification(
        id: 'x4',
        type: NotificationType.activity,
        title: 'Gift card page in progress',
        message: 'Work has started on "Add the gift card page".',
        createdAt: ago(5),
        forClient: true,
      ),
      AppNotification(
        id: 'x5',
        type: NotificationType.activity,
        title: 'Meeting booked',
        message: 'Holiday menu review is set for tomorrow at 3:00 PM.',
        createdAt: ago(20),
        forClient: true,
      ),
    ];
  }
}
