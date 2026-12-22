import 'package:dayflow/features/projects/project_list_item.dart';
import 'package:dayflow/models/project.dart';
import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/widgets/app_icon_button.dart';
import 'package:dayflow/widgets/cards/section_card.dart';
import 'package:dayflow/widgets/cards/section_empty.dart';
import 'package:dayflow/widgets/forms/app_search_field.dart';
import 'package:dayflow/widgets/tabs/tab_fade_in.dart';
import 'package:dayflow/widgets/tabs/underline_tabs.dart';
import 'package:material_ui/material_ui.dart';

/// The projects in one card, with a search field on request and tabs for all,
/// the active and the inactive ones.
class ProjectList extends StatefulWidget {
  const ProjectList({
    super.key,
    required this.projects,
    required this.hasSearch,
    required this.onAdd,
  });

  final List<Project> projects;
  final bool hasSearch;
  final VoidCallback onAdd;

  @override
  State<ProjectList> createState() => _ProjectListState();
}

class _ProjectListState extends State<ProjectList> {
  int _tab = 0;
  String _search = '';

  bool _matches(Project project) => '${project.name} ${project.clientName}'
      .toLowerCase()
      .contains(_search.trim().toLowerCase());

  @override
  Widget build(BuildContext context) {
    final all = widget.projects;
    final active = all.where((project) => project.isActive).toList();
    final inactive = all.where((project) => !project.isActive).toList();
    final shown = [all, active, inactive][_tab].where(_matches).toList();
    return SectionCard(
      title: 'Your projects',
      summary: 'Notes, links and client activities',
      trailing: AppAddButton(label: 'New project', onPressed: widget.onAdd),
      children: [
        if (widget.hasSearch)
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpace.lg,
              0,
              AppSpace.lg,
              AppSpace.md,
            ),
            child: AppSearchField(
              hint: 'Search projects...',
              onChanged: (text) => setState(() => _search = text),
            ),
          ),
        const Divider(),
        UnderlineTabs(
          labels: [
            'All (${all.length})',
            'Active (${active.length})',
            'Inactive (${inactive.length})',
          ],
          selected: _tab,
          onSelect: (tab) => setState(() => _tab = tab),
        ),
        TabFadeIn(
          tab: _tab,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (shown.isEmpty)
                SectionEmpty(
                  all.isEmpty
                      ? 'No projects yet. Add one with the + button.'
                      : 'No projects here.',
                ),
              for (final (index, project) in shown.indexed) ...[
                if (index > 0) const Divider(),
                ProjectListItem(key: ValueKey(project.id), project: project),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
