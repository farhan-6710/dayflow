import 'package:dayflow/data/query.dart';
import 'package:dayflow/features/projects/link_form.dart';
import 'package:dayflow/features/projects/reference_link_row.dart';
import 'package:dayflow/models/reference_link.dart';
import 'package:dayflow/widgets/app_icon_button.dart';
import 'package:dayflow/widgets/cards/section_card.dart';
import 'package:dayflow/widgets/cards/section_empty.dart';
import 'package:dayflow/widgets/forms/form_sheet.dart';
import 'package:dayflow/widgets/load_view.dart';
import 'package:material_ui/material_ui.dart';

/// The References tab of a project: its docs, tickets and articles, to open,
/// add, edit and delete.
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
    return SectionCard(
      title: 'Links',
      summary: 'Docs, tickets and articles',
      trailing: AppAddButton(
        label: 'New link',
        onPressed: () => showFormSheet(
          context,
          title: 'New link',
          form: LinkForm(projectId: projectId, onSaved: links.load),
        ),
      ),
      children: [
        const Divider(),
        LoadView(
          queries: [links],
          builder: (context) => links.data!.isEmpty
              ? const SectionEmpty('No links yet. Add one with the + button.')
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
    );
  }
}
