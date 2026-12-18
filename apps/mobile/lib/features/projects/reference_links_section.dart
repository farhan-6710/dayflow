import 'package:material_ui/material_ui.dart';

import 'package:dayflow/data/app_data.dart';
import 'package:dayflow/features/projects/link_form.dart';
import 'package:dayflow/features/projects/reference_link_row.dart';
import 'package:dayflow/models/reference_link.dart';
import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/widgets/app_card.dart';
import 'package:dayflow/widgets/app_empty_state.dart';
import 'package:dayflow/widgets/app_icon_button.dart';
import 'package:dayflow/widgets/app_section_header.dart';
import 'package:dayflow/widgets/form_sheet.dart';
import 'package:dayflow/widgets/save_with_toast.dart';

/// Docs, tickets and articles kept with a project: add, open, edit, delete.
class ReferenceLinksSection extends StatelessWidget {
  const ReferenceLinksSection({
    super.key,
    required this.projectId,
    required this.links,
  });

  final String projectId;
  final List<ReferenceLink> links;

  Future<void> _add(BuildContext context) async {
    final store = AppDataScope.of(context).links;
    final link = await showFormSheet<ReferenceLink>(
      context,
      title: 'New link',
      form: LinkForm(projectId: projectId),
    );
    if (link == null || !context.mounted) return;
    await saveWithToast(
      context,
      () => store.create(link),
      done: 'Link added',
      failed: 'Could not save the link',
    );
  }

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(AppSpace.lg),
      child: Column(
        children: [
          AppSectionHeader(
            title: 'Reference Links',
            trailing: AppIconButton(
              icon: Icons.add_rounded,
              label: 'New link',
              onPressed: () => _add(context),
            ),
          ),
          if (links.isEmpty)
            const AppEmptyState(
              icon: Icons.link_off_rounded,
              title: 'No links yet',
              message: 'Keep docs, tickets and articles with this project.',
            ),
          for (final (index, link) in links.indexed) ...[
            if (index > 0) const Divider(),
            ReferenceLinkRow(key: ValueKey(link.id), link: link),
          ],
        ],
      ),
    );
  }
}
