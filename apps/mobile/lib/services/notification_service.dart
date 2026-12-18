import 'package:dayflow/models/app_notification.dart';
import 'package:dayflow/services/api_client.dart';

/// The workspace's unread notifications (`/notifications`).
class NotificationService {
  const NotificationService(this._api);

  final ApiClient _api;

  static AppNotification fromRow(Json row) => AppNotification(
    id: row['id'] as String,
    type: row['notification_type'] == 'task'
        ? NotificationType.task
        : NotificationType.reminder,
    title: row['title'] as String,
    message: row['message'] as String,
    createdAt: DateTime.parse(row['created_at'] as String).toLocal(),
  );

  Future<List<AppNotification>> fetchAll() async =>
      (await _api.rows('/notifications')).map(fromRow).toList();

  Future<void> markRead(String id) => _api.row('PATCH', '/notifications/$id');
}
