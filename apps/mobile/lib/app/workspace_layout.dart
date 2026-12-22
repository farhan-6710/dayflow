import 'package:dayflow/app/app_bottom_nav.dart';
import 'package:dayflow/app/app_tab.dart';
import 'package:dayflow/app/fading_page.dart';
import 'package:dayflow/app/workspace_tabs.dart';
import 'package:dayflow/features/dashboard/dashboard_screen.dart';
import 'package:dayflow/features/menu/app_menu.dart';
import 'package:dayflow/features/my_calendar/my_calendar_screen.dart';
import 'package:dayflow/features/profile/profile_screen.dart';
import 'package:dayflow/features/projects/projects_screen.dart';
import 'package:dayflow/features/reminders/reminders_screen.dart';
import 'package:material_ui/material_ui.dart';

/// The signed-in app: five pages, the bottom bar and the menu. Every page stays
/// mounted, so it keeps its filters, search text and selected day.
class WorkspaceLayout extends StatefulWidget {
  const WorkspaceLayout({super.key});

  @override
  State<WorkspaceLayout> createState() => _WorkspaceLayoutState();
}

class _WorkspaceLayoutState extends State<WorkspaceLayout> {
  AppTab _tab = AppTab.home;

  void _open(AppTab tab) => setState(() => _tab = tab);

  Widget _pageFor(AppTab tab) => switch (tab) {
    AppTab.home => DashboardScreen(onOpenTab: _open),
    AppTab.calendar => const MyCalendarScreen(),
    AppTab.projects => const ProjectsScreen(),
    AppTab.reminders => const RemindersScreen(),
    AppTab.profile => const ProfileScreen(),
  };

  @override
  Widget build(BuildContext context) {
    // Landscape is too low for the bar. The menu leads to every page
    final isLandscape =
        MediaQuery.orientationOf(context) == Orientation.landscape;
    return WorkspaceTabs(
      current: _tab,
      open: _open,
      child: Scaffold(
        endDrawer: AppMenu(current: _tab, onSelect: _open),
        body: Stack(
          children: [
            for (final tab in AppTab.values)
              FadingPage(active: tab == _tab, child: _pageFor(tab)),
          ],
        ),
        bottomNavigationBar: isLandscape
            ? null
            : AppBottomNav(current: _tab, onSelect: _open),
      ),
    );
  }
}
