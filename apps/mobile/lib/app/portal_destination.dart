import 'package:material_ui/material_ui.dart';

import 'package:dayflow/app/nav_destination.dart';

/// Every place in the client portal. All four are bottom tabs.
enum PortalDestination implements NavDestination {
  home('Home', 'Dashboard', Icons.home_outlined),
  projects('Projects', 'Projects', Icons.folder_outlined),
  notifications('Alerts', 'Notifications', Icons.notifications_none_rounded),
  more('More', 'More', Icons.notes_rounded);

  const PortalDestination(this.tabLabel, this.drawerLabel, this.icon);

  @override
  final String tabLabel;
  @override
  final String drawerLabel;
  @override
  final IconData icon;

  @override
  IconData get selectedIcon => this == more ? Icons.more_horiz_rounded : icon;
}
