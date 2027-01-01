import 'package:dayflow/constants/app_icons.dart';

/// The pages of the bottom bar, in order.
enum AppTab {
  home('Home', AppIcons.home, '/workspace/dashboard'),
  calendar('My Calendar', AppIcons.tasks, '/workspace/my-calendar'),
  projects('Projects', AppIcons.projects, '/workspace/projects-management'),
  reminders('Reminders', AppIcons.reminders, '/workspace/reminders'),
  profile('Profile', AppIcons.profile, '/workspace/account');

  const AppTab(this.label, this.icon, this.webPath);

  final String label;

  /// From [AppIcons].
  final String icon;

  /// The address of the same page on web, which Flowy knows it by.
  final String webPath;
}
