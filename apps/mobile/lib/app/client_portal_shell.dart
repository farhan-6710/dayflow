import 'package:material_ui/material_ui.dart';

import 'package:dayflow/app/portal_destination.dart';
import 'package:dayflow/app/tab_shell.dart';
import 'package:dayflow/constants/more_menu.dart';
import 'package:dayflow/features/client_portal/portal_dashboard_screen.dart';
import 'package:dayflow/features/client_portal/portal_projects_screen.dart';
import 'package:dayflow/features/more/more_screen.dart';
import 'package:dayflow/features/notifications/notifications_screen.dart';
import 'package:dayflow/models/portal.dart';

/// The client portal: Home, Projects, Alerts and More.
class ClientPortalShell extends StatelessWidget {
  const ClientPortalShell({
    super.key,
    required this.tab,
    required this.onSignOut,
    required this.onOpenPortal,
  });

  final ValueNotifier<PortalDestination> tab;
  final VoidCallback onSignOut;
  final ValueChanged<Portal> onOpenPortal;

  @override
  Widget build(BuildContext context) {
    return TabShell<PortalDestination>(
      tab: tab,
      destinations: PortalDestination.values,
      tabs: PortalDestination.values,
      onSignOut: onSignOut,
      pageFor: (destination) => switch (destination) {
        PortalDestination.home => const PortalDashboardScreen(),
        PortalDestination.projects => const PortalProjectsScreen(),
        PortalDestination.notifications => const NotificationsScreen(
          forClient: true,
        ),
        PortalDestination.more => MoreScreen(
          portal: Portal.client,
          items: MoreMenu.clientPortal,
          onOpenPortal: onOpenPortal,
        ),
      },
    );
  }
}
