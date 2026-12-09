import 'package:material_ui/material_ui.dart';

import 'package:dayflow/app/nav_destination.dart';

/// Every place in the workspace, in drawer order.
/// Daily Reminders has no bottom tab; it opens from the drawer.
enum AppDestination implements NavDestination {
  home('Home', 'Dashboard', Icons.home_outlined),
  tasks('Tasks', 'Tasks Calendar', Icons.check_box_outlined),
  projects('Projects', 'Projects', Icons.folder_outlined),
  clients('Clients', 'Clients', Icons.group_outlined),
  reminders('Reminders', 'Daily Reminders', Icons.event_repeat_outlined),
  more('More', 'More', Icons.notes_rounded);

  const AppDestination(this.tabLabel, this.drawerLabel, this.icon);

  @override
  final String tabLabel;
  @override
  final String drawerLabel;
  @override
  final IconData icon;

  @override
  IconData get selectedIcon => this == more ? Icons.more_horiz_rounded : icon;

  /// The five bottom-bar tabs.
  static const tabs = [home, tasks, projects, clients, more];
}
