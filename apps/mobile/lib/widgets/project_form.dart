import 'package:material_ui/material_ui.dart';

import 'package:dayflow/constants/dummy_data/dummy_projects.dart';
import 'package:dayflow/data/app_data.dart';
import 'package:dayflow/data/list_store.dart';
import 'package:dayflow/models/project.dart';
import 'package:dayflow/widgets/active_switch.dart';
import 'package:dayflow/widgets/app_dropdown_field.dart';
import 'package:dayflow/widgets/app_text_field.dart';
import 'package:dayflow/widgets/form_sheet.dart';

/// New or edit project: name, client (or Personal) and Active.
/// Used on Projects and, with [fixedClientId], on a client's page.
class ProjectForm extends StatefulWidget {
  const ProjectForm({super.key, this.initial, this.fixedClientId});

  /// The project being edited, or null for a new one.
  final Project? initial;

  /// Locks the client, for a project added from that client's page.
  final String? fixedClientId;

  @override
  State<ProjectForm> createState() => _ProjectFormState();
}

class _ProjectFormState extends State<ProjectForm> {
  late final _name = TextEditingController(text: widget.initial?.name);
  late String? _clientId = widget.fixedClientId ?? widget.initial?.clientId;
  late bool _isActive = widget.initial?.isActive ?? true;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Project _build(int projectCount) {
    final initial = widget.initial;
    if (initial != null) {
      return initial.copyWith(
        name: _name.text.trim(),
        clientId: () => _clientId,
        isActive: _isActive,
      );
    }
    const colors = DummyProjects.newColors;
    final now = DateTime.now();
    return Project(
      id: ListStore.newId(),
      name: _name.text.trim(),
      clientId: _clientId,
      color: colors[projectCount % colors.length],
      createdAt: now,
      updatedAt: now,
      isActive: _isActive,
    );
  }

  @override
  Widget build(BuildContext context) {
    final data = AppDataScope.of(context);
    // Inactive clients can't take new work, but a project keeps its own client.
    final clients = data.clients.value
        .where((client) => client.isActive || client.id == _clientId)
        .toList();
    return SheetForm<Project>(
      onSave: () => _build(data.projects.value.length),
      fields: [
        AppTextField(
          label: 'Project name',
          controller: _name,
          validator: requiredField('Project name'),
        ),
        AppDropdownField<String?>(
          label: 'Client',
          value: _clientId,
          options: [
            (null, 'Personal'),
            for (final client in clients) (client.id, client.company),
          ],
          onChanged: widget.fixedClientId == null
              ? (value) => setState(() => _clientId = value)
              : null,
        ),
        ActiveSwitch(
          value: _isActive,
          onChanged: (value) => setState(() => _isActive = value),
        ),
      ],
    );
  }
}
