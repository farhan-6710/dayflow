import 'package:material_ui/material_ui.dart';

import 'package:dayflow/constants/project_colors.dart';
import 'package:dayflow/data/app_data.dart';
import 'package:dayflow/data/query.dart';
import 'package:dayflow/models/project.dart';
import 'package:dayflow/services/client_service.dart';
import 'package:dayflow/services/project_service.dart';
import 'package:dayflow/theme/app_palette.dart';
import 'package:dayflow/theme/app_text_styles.dart';
import 'package:dayflow/widgets/app_dropdown_field.dart';
import 'package:dayflow/widgets/app_text_field.dart';
import 'package:dayflow/widgets/load_view.dart';
import 'package:dayflow/widgets/sheet_form.dart';

/// Adds a project, or edits [project]: name, who it is for, and Active.
class ProjectForm extends StatefulWidget {
  const ProjectForm({super.key, this.project});

  final Project? project;

  @override
  State<ProjectForm> createState() => _ProjectFormState();
}

class _ProjectFormState extends State<ProjectForm> {
  final _clients = Query(getClients);
  late final _name = TextEditingController(text: widget.project?.name);
  late String? _clientId = widget.project?.clientId;
  late bool _isActive = widget.project?.isActive ?? true;

  @override
  void initState() {
    super.initState();
    _clients.load();
  }

  @override
  void dispose() {
    _clients.dispose();
    _name.dispose();
    super.dispose();
  }

  Future<String> _save() async {
    final projects = AppDataScope.of(context).projects;
    final project = widget.project;
    final name = _name.text.trim();
    if (project == null) {
      // New projects take the colours in turn
      final colors = ProjectColors.presets;
      final count = projects.data?.length ?? 0;
      final saved = await createProject(
        name: name,
        colorHex: colors[count % colors.length],
        clientId: _clientId,
      );
      if (!_isActive) await updateProjectStatus(saved.id, isActive: false);
    } else {
      await updateProject(
        project.id,
        name: name,
        colorHex: project.colorHex,
        clientId: _clientId,
      );
      if (_isActive != project.isActive) {
        await updateProjectStatus(project.id, isActive: _isActive);
      }
    }
    await projects.load();
    return project == null ? 'Project added' : 'Project updated';
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return SheetForm(
      onSave: _save,
      fields: [
        AppTextField(
          label: 'Project name',
          controller: _name,
          validator: requiredField('Project name'),
        ),
        LoadView(
          queries: [_clients],
          builder: (context) => AppDropdownField<String?>(
            label: 'Project for',
            value: _clientId,
            options: [
              (null, 'Myself'),
              // Inactive clients take no new work, but a project keeps its own
              for (final client in _clients.data!)
                if (client.isActive || client.id == _clientId)
                  (client.id, client.company),
            ],
            onChanged: (clientId) => setState(() => _clientId = clientId),
          ),
        ),
        SwitchListTile(
          value: _isActive,
          onChanged: (isActive) => setState(() => _isActive = isActive),
          contentPadding: EdgeInsets.zero,
          activeThumbColor: palette.primaryForeground,
          activeTrackColor: palette.primary,
          title: Text(
            'Active',
            style: AppTextStyles.body.copyWith(color: palette.foreground),
          ),
        ),
      ],
    );
  }
}
