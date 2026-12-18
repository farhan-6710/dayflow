import 'package:material_ui/material_ui.dart';

import 'package:dayflow/features/clients/client_actions.dart';
import 'package:dayflow/models/client.dart';
import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/theme/app_palette.dart';
import 'package:dayflow/theme/app_text_styles.dart';
import 'package:dayflow/widgets/app_row_menu.dart';
import 'package:dayflow/widgets/app_status_chip.dart';

/// Company, status and contact, with the actions menu (Edit, Delete).
class ClientDetailHeader extends StatelessWidget {
  const ClientDetailHeader({super.key, required this.client});

  final Client client;

  Future<void> _delete(BuildContext context) async {
    final navigator = Navigator.of(context);
    // The client is gone, so leave their page.
    if (await ClientActions.delete(context, client)) navigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: AppSpace.xs,
            children: [
              Text(
                client.company,
                style: AppTextStyles.sectionTitle.copyWith(
                  color: palette.foreground,
                ),
              ),
              AppStatusChip(isActive: client.isActive),
              Text(
                client.contact,
                style: AppTextStyles.label.copyWith(
                  color: palette.mutedForeground,
                ),
              ),
            ],
          ),
        ),
        AppRowMenu(
          itemName: client.company,
          deleteMessage: ClientActions.deleteMessage,
          onEdit: () => ClientActions.edit(context, client),
          onDelete: () => _delete(context),
        ),
      ],
    );
  }
}
