import 'package:material_ui/material_ui.dart';

import 'package:dayflow/data/app_data.dart';
import 'package:dayflow/features/projects/link_form.dart';
import 'package:dayflow/models/reference_link.dart';
import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/theme/app_palette.dart';
import 'package:dayflow/theme/app_text_styles.dart';
import 'package:dayflow/utils/safe_link.dart';
import 'package:dayflow/widgets/app_row_menu.dart';
import 'package:dayflow/widgets/app_toast.dart';
import 'package:dayflow/widgets/form_sheet.dart';
import 'package:dayflow/widgets/save_with_toast.dart';

/// One link: tap opens it outside the app; the menu edits or deletes it.
class ReferenceLinkRow extends StatelessWidget {
  const ReferenceLinkRow({super.key, required this.link});

  final ReferenceLink link;

  Future<void> _open(BuildContext context) async {
    final opened = await SafeLink.open(link.url);
    if (!opened && context.mounted) {
      showAppToast(context, "Couldn't open this link");
    }
  }

  Future<void> _edit(BuildContext context) async {
    final store = AppDataScope.of(context).links;
    final edited = await showFormSheet<ReferenceLink>(
      context,
      title: 'Edit link',
      form: LinkForm(projectId: link.projectId, initial: link),
    );
    if (edited == null || !context.mounted) return;
    await saveWithToast(
      context,
      () => store.save(edited),
      done: 'Link updated',
      failed: 'Could not save the link',
    );
  }

  Future<bool> _delete(BuildContext context) => saveWithToast(
    context,
    () => AppDataScope.of(context).links.delete(link),
    done: 'Link deleted',
    failed: 'Could not delete the link',
  );

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return InkWell(
      onTap: () => _open(context),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpace.xs),
        child: Row(
          spacing: AppSpace.md,
          children: [
            Icon(Icons.link_rounded, color: palette.mutedForeground),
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
              onEdit: () => _edit(context),
              onDelete: () => _delete(context),
            ),
          ],
        ),
      ),
    );
  }
}
