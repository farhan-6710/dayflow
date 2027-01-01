import 'package:dayflow/app/app_tab.dart';
import 'package:dayflow/constants/app_urls.dart';
import 'package:dayflow/features/projects/project_detail_screen.dart';
import 'package:dayflow/features/settings/settings_screen.dart';
import 'package:dayflow/utils/safe_link.dart';
import 'package:material_ui/material_ui.dart';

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
  // The page is the second part: /workspace/projects-management/…
  final parts = uri.pathSegments;
  final page = '/workspace/${parts.length > 1 ? parts[1] : ''}';
  final tab = AppTab.values.where((tab) => tab.webPath == page).firstOrNull;
  final navigator = Navigator.of(context);

  if (tab == AppTab.projects && parts.length > 2) {
    navigator.pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => ProjectDetailScreen(projectId: parts[2]),
      ),
    );
  } else if (tab != null) {
    navigator.pop();
    openTab(tab);
  } else if (page == '/workspace/settings') {
    navigator.pushReplacement(
      MaterialPageRoute<void>(builder: (_) => const SettingsScreen()),
    );
  } else {
    await SafeLink.open('${AppUrls.web}$uri');
  }
}
