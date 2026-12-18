import 'package:material_ui/material_ui.dart';

import 'package:dayflow/data/app_data.dart';
import 'package:dayflow/features/clients/client_detail_header.dart';
import 'package:dayflow/features/clients/client_sections.dart';
import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/widgets/app_empty_state.dart';
import 'package:dayflow/widgets/detail_scaffold.dart';
import 'package:dayflow/widgets/load_error.dart';
import 'package:dayflow/widgets/underline_tabs.dart';

/// One client: header with its actions, then Overview, Projects, Activities
/// and Private notes. Activities and notes load when the page opens.
class ClientDetailScreen extends StatefulWidget {
  const ClientDetailScreen({super.key, required this.clientId});

  final String clientId;

  @override
  State<ClientDetailScreen> createState() => _ClientDetailScreenState();
}

class _ClientDetailScreenState extends State<ClientDetailScreen> {
  ClientSection _section = ClientSection.overview;

  @override
  void initState() {
    super.initState();
    // After the first frame: loading tells the widgets that are being built.
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    final data = AppDataScope.of(context);
    final id = widget.clientId;
    final projectIds = {
      for (final project in data.projects.value)
        if (project.clientId == id) project.id,
    };
    await Future.wait([
      data.activities.loadPart(
        () => data.services.activities.fetchForClient(id),
        (activity) => projectIds.contains(activity.projectId),
      ),
      data.clientNotes.loadPart(
        () => data.services.clientNotes.fetchFor(id),
        (note) => note.clientId == id,
      ),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final data = AppDataScope.of(context);
    return ListenableBuilder(
      listenable: Listenable.merge([
        data.clients,
        data.projects,
        data.activities,
        data.clientNotes,
      ]),
      builder: (context, _) {
        final client = data.clients.byId(widget.clientId);
        // Shown for a moment after a delete, before the page closes.
        if (client == null) {
          return const DetailScaffold(
            title: 'Client',
            children: [
              AppEmptyState(
                icon: Icons.person_off_outlined,
                title: 'Client not found',
                message: 'They may have been deleted.',
              ),
            ],
          );
        }
        return DetailScaffold(
          title: 'Client',
          onRefresh: _load,
          children: [
            for (final list in [data.activities, data.clientNotes])
              LoadError(list: list),
            ClientDetailHeader(client: client),
            const SizedBox(height: AppSpace.md),
            UnderlineTabs(
              labels: [
                for (final section in ClientSection.values) section.label,
              ],
              selected: _section.index,
              onSelect: (index) =>
                  setState(() => _section = ClientSection.values[index]),
            ),
            const SizedBox(height: AppSpace.lg),
            ClientSections(client: client, section: _section),
          ],
        );
      },
    );
  }
}
