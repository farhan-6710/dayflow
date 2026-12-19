import 'package:material_ui/material_ui.dart';

/// The pages of the bottom bar, in order.
enum AppTab {
  home('Home', Icons.home_outlined),
  tasks('Tasks', Icons.check_box_outlined),
  projects('Projects', Icons.folder_outlined),
  reminders('Reminders', Icons.event_repeat_outlined),
  profile('Profile', Icons.person_outline_rounded);

  const AppTab(this.label, this.icon);

  final String label;
  final IconData icon;
}
