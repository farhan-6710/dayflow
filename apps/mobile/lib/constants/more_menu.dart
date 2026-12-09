import 'package:material_ui/material_ui.dart';

import 'package:dayflow/constants/app_routes.dart';
import 'package:dayflow/constants/brand_manifest.dart';
import 'package:dayflow/models/menu_item.dart';
import 'package:dayflow/models/portal.dart';

/// The rows on the More screens of both portals.
abstract final class MoreMenu {
  static const analytics = MenuItem(
    icon: Icons.bar_chart_rounded,
    title: 'Analytics',
    route: AppRoutes.analytics,
  );
  static const notifications = MenuItem(
    icon: Icons.notifications_none_rounded,
    title: 'Notifications',
    route: AppRoutes.notifications,
  );
  static const account = MenuItem(
    icon: Icons.person_outline_rounded,
    title: 'Account',
    route: AppRoutes.account,
  );
  static const settings = MenuItem(
    icon: Icons.settings_outlined,
    title: 'Settings',
    route: AppRoutes.settings,
  );

  /// The workspace's More list. The portal has Notifications as a tab.
  static const workspace = [analytics, notifications, account, settings];
  static const clientPortal = [analytics, account, settings];

  static const portals = [
    MenuItem(
      icon: Icons.work_outline_rounded,
      title: BrandManifest.workspacePortalLabel,
      subtitle: 'Your owner workspace',
      portal: Portal.workspace,
    ),
    MenuItem(
      icon: Icons.group_outlined,
      title: BrandManifest.clientPortalLabel,
      subtitle: 'View shared projects',
      portal: Portal.client,
    ),
  ];
}
