import 'package:material_ui/material_ui.dart';

import 'package:dayflow/data/app_data.dart';
import 'package:dayflow/features/notifications/notification_list.dart';
import 'package:dayflow/models/app_notification.dart';
import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/widgets/detail_scaffold.dart';
import 'package:dayflow/widgets/page_scaffold.dart';

/// Unread alerts. The workspace splits them into Reminders and Tasks; the
/// client portal shows one list of activity updates, as a tab.
class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key, required this.forClient});

  final bool forClient;

  @override
  Widget build(BuildContext context) {
    final store = AppDataScope.of(context).notifications;
    return ValueListenableBuilder(
      valueListenable: store,
      builder: (context, all, _) {
        List<AppNotification> unread(NotificationType type) => all
            .where((n) => !n.read && n.forClient == forClient && n.type == type)
            .toList();
        final children = forClient
            ? [
                NotificationList(
                  title: 'Updates',
                  notifications: unread(NotificationType.activity),
                  emptyMessage: 'No unread updates on your account.',
                ),
              ]
            : [
                NotificationList(
                  title: 'Reminders',
                  notifications: unread(NotificationType.reminder),
                  emptyMessage:
                      "Alerts appear here when a reminder's time comes.",
                ),
                const SizedBox(height: AppSpace.lg),
                NotificationList(
                  title: 'Tasks',
                  notifications: unread(NotificationType.task),
                  emptyMessage: 'No unread task alerts.',
                ),
              ];
        // In the portal it is a tab; in the workspace it opens on top.
        return forClient
            ? PageScaffold(title: 'Notifications', children: children)
            : DetailScaffold(title: 'Notifications', children: children);
      },
    );
  }
}
