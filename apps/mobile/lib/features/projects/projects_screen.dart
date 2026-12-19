import 'package:material_ui/material_ui.dart';

import 'package:dayflow/data/app_data.dart';
import 'package:dayflow/features/projects/project_form.dart';
import 'package:dayflow/features/projects/project_list.dart';
import 'package:dayflow/features/projects/status_filter_row.dart';
import 'package:dayflow/models/project.dart';
import 'package:dayflow/models/status_filter.dart';
import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/widgets/app_icon_button.dart';
import 'package:dayflow/widgets/app_search_field.dart';
import 'package:dayflow/widgets/form_sheet.dart';
import 'package:dayflow/widgets/load_view.dart';
import 'package:dayflow/widgets/page_scaffold.dart';

/// Projects: search, status filters and the list.
class ProjectsScreen extends StatefulWidget {
  const ProjectsScreen({super.key});

  @override
  State<ProjectsScreen> createState() => _ProjectsScreenState();
}

class _ProjectsScreenState extends State<ProjectsScreen> {
  StatusFilter _filter = StatusFilter.all;
  bool _isSearching = false;
  String _search = '';

  /// Hiding the field also clears what was typed in it.
  void _toggleSearch() => setState(() {
    _isSearching = !_isSearching;
    _search = '';
  });

  bool _isShown(Project project) {
    final text = '${project.name} ${project.clientName}'.toLowerCase();
    return _filter.matches(isActive: project.isActive) &&
        text.contains(_search.trim().toLowerCase());
  }

  @override
  Widget build(BuildContext context) {
    final projects = AppDataScope.of(context).projects;
    return PageScaffold(
      onRefresh: projects.load,
      actions: [
        AppIconButton(
          icon: Icons.search_rounded,
          label: 'Search projects',
          onPressed: _toggleSearch,
        ),
        AppAddButton(
          label: 'New project',
          onPressed: () => showFormSheet(
            context,
            title: 'New project',
            form: const ProjectForm(),
          ),
        ),
      ],
      children: [
        LoadView(
          queries: [projects],
          builder: (context) => _content(projects.data!),
        ),
      ],
    );
  }

  Widget _content(List<Project> projects) {
    final active = projects.where((project) => project.isActive).length;
    return Column(
      spacing: AppSpace.md,
      children: [
        if (_isSearching)
          AppSearchField(
            hint: 'Search projects...',
            onChanged: (text) => setState(() => _search = text),
          ),
        StatusFilterRow(
          total: projects.length,
          active: active,
          selected: _filter,
          onSelect: (filter) => setState(() => _filter = filter),
        ),
        ProjectList(
          projects: projects.where(_isShown).toList(),
          emptyMessage: projects.isEmpty
              ? 'Add one with the + button.'
              : 'Nothing matches this search or filter.',
        ),
      ],
    );
  }
}
