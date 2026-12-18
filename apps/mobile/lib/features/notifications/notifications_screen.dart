import 'package:material_ui/material_ui.dart';

import 'package:dayflow/data/app_data.dart';
import 'package:dayflow/features/notifications/notification_list.dart';
import 'package:dayflow/models/app_notification.dart';
import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/widgets/detail_scaffold.dart';

/// The workspace's unread alerts: Reminders, then Tasks.
class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = AppDataScope.of(context).notifications;
    return ValueListenableBuilder(
      valueListenable: store,
      builder: (context, all, _) {
        List<AppNotification> ofType(NotificationType type) =>
            all.where((notification) => notification.type == type).toList();
        return DetailScaffold(
          title: 'Notifications',
          onRefresh: store.load,
          children: [
            NotificationList(
              title: 'Reminders',
              notifications: ofType(NotificationType.reminder),
              emptyMessage: "Alerts appear here when a reminder's time comes.",
            ),
            const SizedBox(height: AppSpace.lg),
            NotificationList(
              title: 'Tasks',
              notifications: ofType(NotificationType.task),
              emptyMessage: 'No unread task alerts.',
            ),
          ],
        );
      },
    );
  }
}
