import 'package:dayflow/data/query.dart';
import 'package:dayflow/models/client.dart';
import 'package:dayflow/widgets/app_icon_button.dart';
import 'package:dayflow/widgets/menus/app_dropdown.dart';
import 'package:dayflow/widgets/menus/dropdown_row.dart';
import 'package:material_ui/material_ui.dart';

/// The filter button of the tasks calendar: shows only one client's tasks.
/// [clientId] is the chosen client, or null for every task.
class CalendarClientFilter extends StatelessWidget {
  const CalendarClientFilter({
    super.key,
    required this.clients,
    required this.clientId,
    required this.onChanged,
  });

  /// Read when the button is tapped, so it needs no rebuild when they load.
  final Query<List<Client>> clients;
  final String? clientId;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context) {
    // A Builder, so the dropdown opens beside the button
    return Builder(
      builder: (button) => AppIconButton(
        icon: clientId == null
            ? Icons.filter_alt_outlined
            : Icons.filter_alt_rounded,
        label: 'Filter by client',
        onPressed: () async {
          final options = <(String?, String)>[
            (null, 'All clients'),
            for (final client in clients.data ?? <Client>[])
              (client.id, client.company),
          ];
          // The position, because a value can be null ("All clients")
          final picked = await showAppDropdown<int>(
            button,
            rows: [
              for (final (index, (id, name)) in options.indexed)
                DropdownRow(
                  label: name,
                  value: index,
                  isSelected: id == clientId,
                ),
            ],
          );
          if (picked == null) return;
          final (id, _) = options[picked];
          onChanged(id);
        },
      ),
    );
  }
}
