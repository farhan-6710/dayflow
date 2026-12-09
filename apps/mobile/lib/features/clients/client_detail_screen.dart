import 'package:material_ui/material_ui.dart';

import 'package:dayflow/data/app_data.dart';
import 'package:dayflow/features/clients/client_detail_header.dart';
import 'package:dayflow/features/clients/client_sections.dart';
import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/widgets/app_empty_state.dart';
import 'package:dayflow/widgets/detail_scaffold.dart';
import 'package:dayflow/widgets/underline_tabs.dart';

/// One client: header with its actions, then Overview, Projects, Activities
/// and Conversation.
class ClientDetailScreen extends StatefulWidget {
  const ClientDetailScreen({super.key, required this.clientId});

  final String clientId;

  @override
  State<ClientDetailScreen> createState() => _ClientDetailScreenState();
}

class _ClientDetailScreenState extends State<ClientDetailScreen> {
  ClientSection _section = ClientSection.overview;

  @override
  Widget build(BuildContext context) {
    final data = AppDataScope.of(context);
    return ListenableBuilder(
      listenable: Listenable.merge([
        data.clients,
        data.projects,
        data.activities,
        data.messages,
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
          children: [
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
