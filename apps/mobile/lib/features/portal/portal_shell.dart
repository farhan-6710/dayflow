import 'package:material_ui/material_ui.dart';

import 'package:dayflow/data/query.dart';
import 'package:dayflow/features/portal/portal_home.dart';
import 'package:dayflow/features/portal/portal_menu.dart';
import 'package:dayflow/services/portal_service.dart';

/// The client portal: its home page and the menu. It loads what is shared with
/// this client, and again when the app comes back to the front.
class PortalShell extends StatefulWidget {
  const PortalShell({super.key});

  @override
  State<PortalShell> createState() => _PortalShellState();
}

class _PortalShellState extends State<PortalShell> {
  final _projects = Query(getPortalProjects);
  final _activities = Query(getPortalActivities);
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _load();
    _lifecycle = AppLifecycleListener(onResume: _load);
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _projects.dispose();
    _activities.dispose();
    super.dispose();
  }

  Future<void> _load() => Future.wait([_projects.load(), _activities.load()]);

  @override
  Widget build(BuildContext context) => Scaffold(
    endDrawer: const PortalMenu(),
    body: PortalHome(
      projects: _projects,
      activities: _activities,
      onRefresh: _load,
    ),
  );
}
