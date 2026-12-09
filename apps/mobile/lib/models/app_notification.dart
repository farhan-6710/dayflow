import 'package:dayflow/models/has_id.dart';

/// What a notification is about. The client portal gets activity updates.
enum NotificationType { reminder, task, activity }

/// One alert in a Notifications inbox, unread until marked read.
class AppNotification implements HasId {
  const AppNotification({
    required this.id,
    required this.type,
    required this.title,
    required this.message,
    required this.createdAt,
    this.forClient = false,
    this.read = false,
  });

  @override
  final String id;
  final NotificationType type;
  final String title;
  final String message;
  final DateTime createdAt;

  /// True for the client portal's inbox, false for the workspace owner's.
  final bool forClient;
  final bool read;

  AppNotification markedRead() => AppNotification(
    id: id,
    type: type,
    title: title,
    message: message,
    createdAt: createdAt,
    forClient: forClient,
    read: true,
  );
}
