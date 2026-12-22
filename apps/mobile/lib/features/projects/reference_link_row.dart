import 'package:dayflow/features/projects/link_form.dart';
import 'package:dayflow/models/reference_link.dart';
import 'package:dayflow/services/link_service.dart';
import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/theme/app_palette.dart';
import 'package:dayflow/theme/app_text_styles.dart';
import 'package:dayflow/utils/safe_link.dart';
import 'package:dayflow/widgets/saving_row.dart';
import 'package:dayflow/widgets/forms/form_sheet.dart';
import 'package:dayflow/widgets/menus/app_row_menu.dart';
import 'package:dayflow/widgets/toast/app_toast.dart';
import 'package:dayflow/widgets/toast/save_with_toast.dart';
import 'package:material_ui/material_ui.dart';

/// One link: tap opens it outside the app; the menu edits or deletes it.
class ReferenceLinkRow extends StatelessWidget {
  const ReferenceLinkRow({
    super.key,
    required this.link,
    required this.onChanged,
  });

  final ReferenceLink link;

  /// Loads the project's links again.
  final Future<void> Function() onChanged;

  Future<void> _open(BuildContext context) async {
    final opened = await SafeLink.open(link.url);
    if (!opened && context.mounted) {
      showAppToast(context, "Couldn't open this link");
    }
  }

  Future<void> _delete(BuildContext context) => saveWithToast(
    context,
    () async {
      await deleteLink(link.id);
      await onChanged();
    },
    done: 'Link deleted',
    savingText: 'Deleting link',
    item: link.displayName,
    savingRowId: link.id,
  );

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return SavingRow(
      id: link.id,
      child: InkWell(
        onTap: () => _open(context),
        child: Padding(
          padding: const EdgeInsets.only(left: AppSpace.lg, right: AppSpace.xs),
          child: Row(
            spacing: AppSpace.md,
            children: [
              Icon(Icons.link_rounded, color: palette.brandText),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      link.displayName,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.body.copyWith(
                        color: palette.foreground,
                      ),
                    ),
                    if (link.label.isNotEmpty)
                      Text(
                        link.url,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.caption.copyWith(
                          color: palette.mutedForeground,
                        ),
                      ),
                  ],
                ),
              ),
              AppRowMenu(
                itemName: link.displayName,
                onEdit: () => showFormSheet(
                  context,
                  title: 'Edit link',
                  form: LinkForm(
                    projectId: link.projectId,
                    link: link,
                    onSaved: onChanged,
                  ),
                ),
                onDelete: () => _delete(context),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
