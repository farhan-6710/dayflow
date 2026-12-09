import 'package:material_ui/material_ui.dart';

import 'package:dayflow/constants/app_routes.dart';
import 'package:dayflow/features/clients/client_actions.dart';
import 'package:dayflow/models/client.dart';
import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/theme/app_palette.dart';
import 'package:dayflow/theme/app_text_styles.dart';
import 'package:dayflow/widgets/app_row_menu.dart';
import 'package:dayflow/widgets/app_status_chip.dart';

/// One client row: company, contact, status chip and the row menu.
/// Tapping it opens the client's page.
class ClientListItem extends StatelessWidget {
  const ClientListItem({super.key, required this.client});

  final Client client;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return InkWell(
      onTap: () =>
          Navigator.of(context)
              .pushNamed(AppRoutes.client, arguments: client.id),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(AppSpace.lg, 10, AppSpace.xs, 10),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 2,
                children: [
                  Text(
                    client.company,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.cardTitle.copyWith(
                      color: palette.foreground,
                    ),
                  ),
                  Text(
                    client.contact,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.label.copyWith(
                      color: palette.mutedForeground,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSpace.sm),
            AppStatusChip(isActive: client.isActive),
            AppRowMenu(
              itemName: client.company,
              deleteMessage: ClientActions.deleteMessage,
              onEdit: () => ClientActions.edit(context, client),
              onDelete: () => ClientActions.delete(context, client),
            ),
          ],
        ),
      ),
    );
  }
}
