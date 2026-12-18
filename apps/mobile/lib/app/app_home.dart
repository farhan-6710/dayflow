import 'package:material_ui/material_ui.dart';

import 'package:dayflow/app/app_destination.dart';
import 'package:dayflow/app/app_shell.dart';
import 'package:dayflow/app/client_portal_shell.dart';
import 'package:dayflow/app/portal_destination.dart';
import 'package:dayflow/features/auth/sign_in_screen.dart';
import 'package:dayflow/models/portal.dart';

/// The first page: a portal's tabs, or Sign in when [portal] is null.
class AppHome extends StatelessWidget {
  const AppHome({
    super.key,
    required this.portal,
    required this.workspaceTab,
    required this.portalTab,
    required this.onOpenPortal,
  });

  final Portal? portal;
  final ValueNotifier<AppDestination> workspaceTab;
  final ValueNotifier<PortalDestination> portalTab;
  final ValueChanged<Portal> onOpenPortal;

  @override
  Widget build(BuildContext context) => switch (portal) {
    null => const SignInScreen(),
    Portal.workspace => AppShell(tab: workspaceTab, onOpenPortal: onOpenPortal),
    Portal.client => ClientPortalShell(
      tab: portalTab,
      onOpenPortal: onOpenPortal,
    ),
  };
}
