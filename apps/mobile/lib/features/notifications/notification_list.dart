import 'package:material_ui/material_ui.dart';

import 'package:dayflow/data/app_data.dart';
import 'package:dayflow/models/app_notification.dart';
import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/theme/app_palette.dart';
import 'package:dayflow/theme/app_text_styles.dart';
import 'package:dayflow/utils/time_ago.dart';
import 'package:dayflow/widgets/app_card.dart';
import 'package:dayflow/widgets/app_empty_state.dart';
import 'package:dayflow/widgets/app_section_header.dart';
import 'package:dayflow/widgets/save_with_toast.dart';

/// A titled card of unread notifications, newest first, each with Mark read.
class NotificationList extends StatelessWidget {
  const NotificationList({
    super.key,
    required this.title,
    required this.notifications,
    required this.emptyMessage,
  });

  final String title;
  final List<AppNotification> notifications;
  final String emptyMessage;

  Future<bool> _markRead(BuildContext context, AppNotification notification) =>
      saveWithToast(
        context,
        () => AppDataScope.of(context).notifications.markRead(notification),
        done: 'Marked as read',
        failed: 'Could not mark it as read',
      );

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final now = DateTime.now();
    return AppCard(
      padding: const EdgeInsets.all(AppSpace.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppSectionHeader(title: title),
          if (notifications.isEmpty)
            AppEmptyState(
              icon: Icons.notifications_off_outlined,
              title: 'All caught up',
              message: emptyMessage,
            ),
          for (final (index, notification) in notifications.indexed) ...[
            if (index > 0) const Divider(),
            Padding(
              key: ValueKey(notification.id),
              padding: const EdgeInsets.symmetric(vertical: AppSpace.sm),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 2,
                children: [
                  Text(
                    notification.title,
                    style: AppTextStyles.cardTitle.copyWith(
                      color: palette.foreground,
                    ),
                  ),
                  Text(
                    notification.message,
                    style: AppTextStyles.label.copyWith(
                      color: palette.mutedForeground,
                    ),
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          timeAgo(notification.createdAt, now),
                          style: AppTextStyles.caption.copyWith(
                            color: palette.mutedForeground,
                          ),
                        ),
                      ),
                      TextButton(
                        onPressed: () => _markRead(context, notification),
                        child: Text(
                          'Mark read',
                          semanticsLabel: 'Mark ${notification.title} read',
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
