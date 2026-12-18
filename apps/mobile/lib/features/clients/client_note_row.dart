import 'package:material_ui/material_ui.dart';

import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/models/client_note.dart';
import 'package:dayflow/theme/app_palette.dart';
import 'package:dayflow/theme/app_text_styles.dart';
import 'package:dayflow/utils/date_formatters.dart';
import 'package:dayflow/utils/time_text.dart';
import 'package:dayflow/widgets/app_row_menu.dart';

/// One private note: text, when it was written and whether it was edited.
class ClientNoteRow extends StatelessWidget {
  const ClientNoteRow({
    super.key,
    required this.note,
    required this.onEdit,
    required this.onDelete,
  });

  final ClientNote note;
  final VoidCallback onEdit;

  /// Runs once the user has confirmed.
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final written = note.writtenAt;
    final when =
        '${DateFormatters.weekdayMonthDay(written)}, '
        '${TimeText.format(TimeOfDay.fromDateTime(written))}'
        '${note.isEdited ? ' · edited' : ''}';
    return Container(
      padding: const EdgeInsets.fromLTRB(
        AppSpace.md,
        AppSpace.sm,
        0,
        AppSpace.sm,
      ),
      decoration: BoxDecoration(
        color: palette.secondary,
        borderRadius: BorderRadius.circular(AppRadius.control),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: AppSpace.xs,
              children: [
                Text(
                  note.body,
                  style: AppTextStyles.body.copyWith(color: palette.foreground),
                ),
                Text(
                  when,
                  style: AppTextStyles.caption.copyWith(
                    color: palette.mutedForeground,
                  ),
                ),
              ],
            ),
          ),
          AppRowMenu(itemName: 'this note', onEdit: onEdit, onDelete: onDelete),
        ],
      ),
    );
  }
}
