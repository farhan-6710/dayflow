import 'package:dayflow/data/app_data_scope.dart';
import 'package:dayflow/features/assistant/assistant_button.dart';
import 'package:dayflow/features/projects/project_form.dart';
import 'package:dayflow/features/projects/project_list.dart';
import 'package:dayflow/features/projects/projects_banner.dart';
import 'package:dayflow/widgets/app_icon_button.dart';
import 'package:dayflow/widgets/forms/form_sheet.dart';
import 'package:dayflow/widgets/load_view.dart';
import 'package:dayflow/widgets/page/page_scaffold.dart';
import 'package:material_ui/material_ui.dart';

/// Projects: every project, with search and tabs for the status.
class ProjectsScreen extends StatefulWidget {
  const ProjectsScreen({super.key});

  @override
  State<ProjectsScreen> createState() => _ProjectsScreenState();
}

class _ProjectsScreenState extends State<ProjectsScreen> {
  bool _isSearching = false;

  @override
  Widget build(BuildContext context) {
    final projects = AppDataScope.of(context).projects;
    return PageScaffold(
      onRefresh: projects.load,
      banner: const ProjectsBanner(),
      actions: [
        AppIconButton(
          icon: Icons.search_rounded,
          label: 'Search projects',
          onPressed: () => setState(() => _isSearching = !_isSearching),
        ),
        const AssistantButton(),
      ],
      children: [
        LoadView(
          queries: [projects],
          builder: (context) => ProjectList(
            // Hiding the field starts the list again, without a search
            key: ValueKey(_isSearching),
            projects: projects.data!,
            hasSearch: _isSearching,
            onAdd: () => showFormSheet(
              context,
              title: 'New project',
              form: const ProjectForm(),
            ),
          ),
        ),
      ],
    );
  }
}
