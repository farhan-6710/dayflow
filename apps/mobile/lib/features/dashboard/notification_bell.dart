import 'package:material_ui/material_ui.dart';

import 'package:dayflow/constants/app_routes.dart';
import 'package:dayflow/data/app_data.dart';
import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/theme/app_palette.dart';

/// The bell in the Home top bar: opens Notifications and shows how many of
/// the owner's alerts are unread.
class NotificationBell extends StatelessWidget {
  const NotificationBell({super.key});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return ValueListenableBuilder(
      valueListenable: AppDataScope.of(context).notifications,
      builder: (context, notifications, _) {
        final unread = notifications
            .where((n) => !n.read && !n.forClient)
            .length;
        return IconButton(
          tooltip: unread == 0
              ? 'Notifications'
              : 'Notifications, $unread unread',
          constraints: const BoxConstraints.tightFor(
            width: AppSizes.tapTarget,
            height: AppSizes.tapTarget,
          ),
          onPressed: () =>
              Navigator.of(context).pushNamed(AppRoutes.notifications),
          icon: Badge(
            isLabelVisible: unread > 0,
            backgroundColor: palette.chartAccent,
            label: Text('$unread'),
            child: Icon(
              Icons.notifications_none_rounded,
              color: palette.foreground,
            ),
          ),
        );
      },
    );
  }
}
