import 'package:material_ui/material_ui.dart';

import 'package:dayflow/app/app_destination.dart';
import 'package:dayflow/app/tab_shell.dart';
import 'package:dayflow/constants/more_menu.dart';
import 'package:dayflow/features/clients/clients_screen.dart';
import 'package:dayflow/features/dashboard/dashboard_screen.dart';
import 'package:dayflow/features/more/more_screen.dart';
import 'package:dayflow/features/projects/projects_screen.dart';
import 'package:dayflow/features/reminders/reminders_screen.dart';
import 'package:dayflow/features/tasks/tasks_calendar_screen.dart';
import 'package:dayflow/models/portal.dart';

/// The workspace: five tabs, with Daily Reminders in the drawer.
class AppShell extends StatelessWidget {
  const AppShell({
    super.key,
    required this.tab,
    required this.onSignOut,
    required this.onOpenPortal,
  });

  final ValueNotifier<AppDestination> tab;
  final VoidCallback onSignOut;
  final ValueChanged<Portal> onOpenPortal;

  @override
  Widget build(BuildContext context) {
    return TabShell<AppDestination>(
      tab: tab,
      destinations: AppDestination.values,
      tabs: AppDestination.tabs,
      onSignOut: onSignOut,
      pageFor: (destination) => switch (destination) {
        AppDestination.home => const DashboardScreen(),
        AppDestination.tasks => const TasksCalendarScreen(),
        AppDestination.projects => const ProjectsScreen(),
        AppDestination.clients => const ClientsScreen(),
        AppDestination.reminders => const RemindersScreen(),
        AppDestination.more => MoreScreen(
          portal: Portal.workspace,
          items: MoreMenu.workspace,
          onOpenPortal: onOpenPortal,
        ),
      },
    );
  }
}
