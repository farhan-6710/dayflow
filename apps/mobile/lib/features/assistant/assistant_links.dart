import 'package:material_ui/material_ui.dart';

import 'package:dayflow/app/app_tab.dart';
import 'package:dayflow/constants/app_urls.dart';
import 'package:dayflow/features/projects/project_detail_screen.dart';
import 'package:dayflow/features/settings/settings_screen.dart';
import 'package:dayflow/utils/safe_link.dart';

/// Opens a link from Flowy's answer. Flowy writes web addresses; the app opens
/// its own page for them, and a page only the web has in the browser.
Future<void> openAssistantLink(
  BuildContext context,
  String link,
  ValueChanged<AppTab> openTab,
) async {
  final uri = Uri.tryParse(link.trim());
  if (uri == null) return;
  if (uri.hasScheme) {
    await SafeLink.open(link);
    return;
  }
  final parts = uri.pathSegments;
  final page = parts.length > 1 ? parts[1] : '';
  final navigator = Navigator.of(context);
  void leaveFor(AppTab tab) {
    navigator.pop();
    openTab(tab);
  }

  switch (page) {
    case 'projects-management' when parts.length > 2:
      navigator.pushReplacement(
        MaterialPageRoute<void>(
          builder: (_) => ProjectDetailScreen(projectId: parts[2]),
        ),
      );
    case 'projects-management':
      leaveFor(AppTab.projects);
    case 'tasks-calendar':
      leaveFor(AppTab.tasks);
    case 'dashboard':
      leaveFor(AppTab.home);
    case 'reminders':
      leaveFor(AppTab.reminders);
    case 'account':
      leaveFor(AppTab.profile);
    case 'settings':
      navigator.pushReplacement(
        MaterialPageRoute<void>(builder: (_) => const SettingsScreen()),
      );
    default:
      await SafeLink.open('${AppUrls.web}$uri');
  }
}
