import 'package:dayflow/constants/app_icons.dart';
import 'package:dayflow/data/app_data_scope.dart';
import 'package:dayflow/data/portal_store.dart';
import 'package:dayflow/features/menu/menu_row.dart';
import 'package:dayflow/models/app_portal.dart';
import 'package:material_ui/material_ui.dart';

/// The way to the other side of the app: to the client portal for someone's
/// client, and from there back to the workspace.
class SwitchPortalRow extends StatelessWidget {
  const SwitchPortalRow({super.key});

  @override
  Widget build(BuildContext context) {
    final isClient = AppDataScope.of(context).isClient;
    return ListenableBuilder(
      listenable: Listenable.merge([isClient, portal]),
      builder: (context, _) {
        if (portal.value == AppPortal.client) {
          return MenuRow(
            icon: AppIcons.home,
            label: 'My workspace',
            note: 'Your own tasks and projects',
            onTap: () => portal.choose(AppPortal.workspace),
          );
        }
        if (isClient.data != true) return const SizedBox.shrink();
        return MenuRow(
          icon: AppIcons.projects,
          label: 'Client portal',
          note: 'Projects freelancers share with you',
          onTap: () => portal.choose(AppPortal.client),
        );
      },
    );
  }
}
