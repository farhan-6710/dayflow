import 'package:material_ui/material_ui.dart';

import 'package:dayflow/features/clients/client_list_item.dart';
import 'package:dayflow/models/client.dart';
import 'package:dayflow/widgets/app_card.dart';
import 'package:dayflow/widgets/app_empty_state.dart';

/// The filtered clients in one card, or an empty state.
class ClientList extends StatelessWidget {
  const ClientList({super.key, required this.clients});

  final List<Client> clients;

  @override
  Widget build(BuildContext context) {
    if (clients.isEmpty) {
      return const AppEmptyState(
        icon: Icons.group_off_outlined,
        title: 'No clients',
        message: 'Nothing matches this search or filter.',
      );
    }
    return AppCard(
      child: Column(
        children: [
          for (final (index, client) in clients.indexed) ...[
            if (index > 0) const Divider(),
            ClientListItem(key: ValueKey(client.id), client: client),
          ],
        ],
      ),
    );
  }
}
