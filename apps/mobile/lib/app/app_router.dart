import 'package:material_ui/material_ui.dart';

import 'package:dayflow/app/app_destination.dart';
import 'package:dayflow/app/nav_destination.dart';
import 'package:dayflow/app/portal_destination.dart';
import 'package:dayflow/constants/app_routes.dart';
import 'package:dayflow/features/account/account_screen.dart';
import 'package:dayflow/features/account/quick_links_card.dart';
import 'package:dayflow/features/analytics/analytics_screen.dart';
import 'package:dayflow/features/client_portal/portal_analytics_screen.dart';
import 'package:dayflow/features/client_portal/portal_project_screen.dart';
import 'package:dayflow/features/clients/client_detail_screen.dart';
import 'package:dayflow/features/notifications/notifications_screen.dart';
import 'package:dayflow/features/projects/note_screen.dart';
import 'package:dayflow/features/projects/project_detail_screen.dart';
import 'package:dayflow/features/settings/settings_screen.dart';
import 'package:dayflow/models/portal.dart';

/// Builds the screen for each name in [AppRoutes]. Features open screens by
/// name (`Navigator.pushNamed`), so they never import each other. Shared
/// names (Analytics, Account) build the page of the portal that is showing.
class AppRouter {
  const AppRouter({
    required this.portal,
    required this.workspaceTab,
    required this.portalTab,
  });

  final Portal portal;
  final ValueNotifier<AppDestination> workspaceTab;
  final ValueNotifier<PortalDestination> portalTab;

  bool get _isClient => portal == Portal.client;

  Route<void>? build(RouteSettings settings) {
    final argument = settings.arguments;
    final Widget? screen = switch (settings.name) {
      AppRoutes.project => ProjectDetailScreen(projectId: argument! as String),
      AppRoutes.note => _note(argument! as NoteRouteArgs),
      AppRoutes.client => ClientDetailScreen(clientId: argument! as String),
      AppRoutes.notifications => NotificationsScreen(forClient: _isClient),
      AppRoutes.analytics =>
        _isClient ? const PortalAnalyticsScreen() : const AnalyticsScreen(),
      AppRoutes.account => AccountScreen(
        portal: portal,
        quickLinks: _quickLinks(),
      ),
      AppRoutes.settings => const SettingsScreen(),
      AppRoutes.portalProject => PortalProjectScreen(
        projectId: argument! as String,
      ),
      _ => null,
    };
    if (screen == null) return null;
    return MaterialPageRoute(settings: settings, builder: (_) => screen);
  }

  NoteScreen _note(NoteRouteArgs args) =>
      NoteScreen(projectId: args.projectId, noteId: args.noteId);

  /// Account's shortcuts: back to the shell on a tab, or on to Settings.
  List<QuickLink> _quickLinks() {
    QuickLink tab<T extends NavDestination>(
      ValueNotifier<T> notifier,
      T destination,
      String label,
    ) => (
      label: label,
      icon: destination.icon,
      onTap: (context) {
        notifier.value = destination;
        Navigator.of(context).popUntil((route) => route.isFirst);
      },
    );
    return [
      if (_isClient) ...[
        tab(portalTab, PortalDestination.home, 'Dashboard'),
        tab(portalTab, PortalDestination.projects, 'Projects'),
      ] else ...[
        tab(workspaceTab, AppDestination.home, 'Dashboard'),
        tab(workspaceTab, AppDestination.tasks, 'Tasks'),
        tab(workspaceTab, AppDestination.projects, 'Projects'),
      ],
      (
        label: 'Settings',
        icon: Icons.settings_outlined,
        onTap: (context) =>
            Navigator.of(context).pushReplacementNamed(AppRoutes.settings),
      ),
    ];
  }
}
