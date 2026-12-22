import 'package:dayflow/constants/app_icons.dart';

/// The pages of the bottom bar, in order.
enum AppTab {
  home('Home', AppIcons.home),
  calendar('My Calendar', AppIcons.tasks),
  projects('Projects', AppIcons.projects),
  reminders('Reminders', AppIcons.reminders),
  profile('Profile', AppIcons.profile);

  const AppTab(this.label, this.icon);

  final String label;

  /// From [AppIcons].
  final String icon;
}
