import 'package:dayflow/models/has_id.dart';

/// What a notification is about.
enum NotificationType { reminder, task }

/// One unread alert of the workspace.
class AppNotification implements HasId {
  const AppNotification({
    required this.id,
    required this.type,
    required this.title,
    required this.message,
    required this.createdAt,
  });

  @override
  final String id;
  final NotificationType type;
  final String title;
  final String message;
  final DateTime createdAt;
}
