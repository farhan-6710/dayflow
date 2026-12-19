import 'package:material_ui/material_ui.dart';

import 'package:dayflow/data/query.dart';
import 'package:dayflow/features/projects/link_form.dart';
import 'package:dayflow/features/projects/reference_link_row.dart';
import 'package:dayflow/models/reference_link.dart';
import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/widgets/app_card.dart';
import 'package:dayflow/widgets/app_empty_state.dart';
import 'package:dayflow/widgets/app_icon_button.dart';
import 'package:dayflow/widgets/app_section_header.dart';
import 'package:dayflow/widgets/form_sheet.dart';
import 'package:dayflow/widgets/load_view.dart';

/// The References tab of a project: docs, tickets and articles kept with a project: add, open, edit, delete.
class ReferenceLinksSection extends StatelessWidget {
  const ReferenceLinksSection({
    super.key,
    required this.projectId,
    required this.links,
  });

  final String projectId;
  final Query<List<ReferenceLink>> links;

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
              onPressed: () => showFormSheet(
                context,
                title: 'New link',
                form: LinkForm(projectId: projectId, onSaved: links.load),
              ),
            ),
          ),
          LoadView(
            queries: [links],
            builder: (context) => links.data!.isEmpty
                ? const AppEmptyState(
                    icon: Icons.link_off_rounded,
                    title: 'No links yet',
                    message:
                        'Keep docs, tickets and articles with this project.',
                  )
                : Column(
                    children: [
                      for (final (index, link) in links.data!.indexed) ...[
                        if (index > 0) const Divider(),
                        ReferenceLinkRow(
                          key: ValueKey(link.id),
                          link: link,
                          onChanged: links.load,
                        ),
                      ],
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}
