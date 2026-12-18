import 'package:material_ui/material_ui.dart';

import 'package:dayflow/data/app_data.dart';
import 'package:dayflow/models/metric.dart';
import 'package:dayflow/models/project.dart';
import 'package:dayflow/models/status_filter.dart';
import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/widgets/app_icon_button.dart';
import 'package:dayflow/widgets/app_search_field.dart';
import 'package:dayflow/widgets/load_error.dart';
import 'package:dayflow/widgets/metric_grid.dart';
import 'package:dayflow/widgets/page_scaffold.dart';
import 'package:dayflow/widgets/project_actions.dart';
import 'package:dayflow/widgets/project_list.dart';
import 'package:dayflow/widgets/status_filter_row.dart';

/// Projects: metrics, a toggled search field, status filters and the list.
class ProjectsScreen extends StatefulWidget {
  const ProjectsScreen({super.key});

  @override
  State<ProjectsScreen> createState() => _ProjectsScreenState();
}

class _ProjectsScreenState extends State<ProjectsScreen> {
  StatusFilter _filter = StatusFilter.all;
  bool _searching = false;
  String _query = '';

  bool _matches(Project project, AppData data) =>
      _filter.matches(isActive: project.isActive) &&
      '${project.name} ${data.clientName(project.clientId)}'
          .toLowerCase()
          .contains(_query.toLowerCase());

  @override
  Widget build(BuildContext context) {
    final data = AppDataScope.of(context);
    return ListenableBuilder(
      listenable: Listenable.merge([data.projects, data.clients]),
      builder: (context, _) {
        final projects = data.projects.value;
        final active = projects.where((project) => project.isActive).length;
        return PageScaffold(
          title: 'Projects',
          onRefresh: data.projects.load,
          actions: [
            AppIconButton(
              icon: Icons.search_rounded,
              label: 'Search projects',
              // Hiding the field also clears what was typed in it.
              onPressed: () => setState(() {
                _searching = !_searching;
                _query = '';
              }),
            ),
            AppAddButton(
              label: 'New project',
              onPressed: () => ProjectActions.add(context),
            ),
          ],
          children: [
            LoadError(list: data.projects),
            MetricGrid(
              roundTile: true,
              items: [
                Metric(
                  label: 'Total',
                  value: '${projects.length}',
                  icon: Icons.folder_outlined,
                ),
                Metric(
                  label: 'Active',
                  value: '$active',
                  icon: Icons.check_circle_outline_rounded,
                ),
              ],
            ),
            const SizedBox(height: AppSpace.md),
            AnimatedSize(
              duration: const Duration(milliseconds: 180),
              child: _searching
                  ? Padding(
                      padding: const EdgeInsets.only(bottom: AppSpace.md),
                      child: AppSearchField(
                        hint: 'Search projects...',
                        onChanged: (value) => setState(() => _query = value),
                      ),
                    )
                  : const SizedBox(width: double.infinity),
            ),
            StatusFilterRow(
              allLabel: 'All Projects',
              total: projects.length,
              active: active,
              selected: _filter,
              onSelect: (filter) => setState(() => _filter = filter),
            ),
            const SizedBox(height: AppSpace.md),
            ProjectList(
              projects: projects
                  .where((project) => _matches(project, data))
                  .toList(),
            ),
          ],
        );
      },
    );
  }
}
