import 'package:material_ui/material_ui.dart';

import 'package:dayflow/data/app_data.dart';
import 'package:dayflow/features/clients/client_actions.dart';
import 'package:dayflow/features/clients/client_list.dart';
import 'package:dayflow/models/client.dart';
import 'package:dayflow/models/metric.dart';
import 'package:dayflow/models/status_filter.dart';
import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/widgets/app_icon_button.dart';
import 'package:dayflow/widgets/app_search_field.dart';
import 'package:dayflow/widgets/load_error.dart';
import 'package:dayflow/widgets/metric_grid.dart';
import 'package:dayflow/widgets/page_scaffold.dart';
import 'package:dayflow/widgets/status_filter_row.dart';

/// Clients: metrics, a search field, status filters and the list.
class ClientsScreen extends StatefulWidget {
  const ClientsScreen({super.key});

  @override
  State<ClientsScreen> createState() => _ClientsScreenState();
}

class _ClientsScreenState extends State<ClientsScreen> {
  final _searchFocus = FocusNode();
  StatusFilter _filter = StatusFilter.all;
  String _query = '';

  @override
  void dispose() {
    _searchFocus.dispose();
    super.dispose();
  }

  bool _matches(Client client) =>
      _filter.matches(isActive: client.isActive) &&
      '${client.company} ${client.contact} ${client.email}'
          .toLowerCase()
          .contains(_query.toLowerCase());

  @override
  Widget build(BuildContext context) {
    final store = AppDataScope.of(context).clients;
    return ValueListenableBuilder(
      valueListenable: store,
      builder: (context, clients, _) {
        final active = clients.where((client) => client.isActive).length;
        return PageScaffold(
          title: 'Clients',
          onRefresh: store.load,
          actions: [
            AppIconButton(
              icon: Icons.search_rounded,
              label: 'Search clients',
              onPressed: _searchFocus.requestFocus,
            ),
            AppAddButton(
              label: 'New client',
              onPressed: () => ClientActions.add(context),
            ),
          ],
          children: [
            LoadError(list: store),
            MetricGrid(
              roundTile: true,
              items: [
                Metric(
                  label: 'Total',
                  value: '${clients.length}',
                  icon: Icons.person_outline_rounded,
                ),
                Metric(
                  label: 'Active',
                  value: '$active',
                  icon: Icons.check_circle_outline_rounded,
                ),
              ],
            ),
            const SizedBox(height: AppSpace.md),
            AppSearchField(
              hint: 'Search clients, company or email...',
              focusNode: _searchFocus,
              onChanged: (value) => setState(() => _query = value),
            ),
            const SizedBox(height: AppSpace.md),
            StatusFilterRow(
              allLabel: 'All Clients',
              total: clients.length,
              active: active,
              selected: _filter,
              onSelect: (filter) => setState(() => _filter = filter),
            ),
            const SizedBox(height: AppSpace.md),
            ClientList(clients: clients.where(_matches).toList()),
          ],
        );
      },
    );
  }
}
