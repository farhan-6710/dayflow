import 'package:material_ui/material_ui.dart';

import 'package:dayflow/features/client_activities/activity_builder.dart';
import 'package:dayflow/features/client_activities/activity_kind_fields.dart';
import 'package:dayflow/features/client_activities/activity_kind_values.dart';
import 'package:dayflow/models/client_activity.dart';
import 'package:dayflow/utils/time_text.dart';
import 'package:dayflow/widgets/app_dropdown_field.dart';
import 'package:dayflow/widgets/app_text_field.dart';
import 'package:dayflow/widgets/form_sheet.dart';

/// New or edit task or meeting: project (only when new), title, description and
/// status, then the fields of its [kind]. Saves a [ClientActivity].
class ActivityForm extends StatefulWidget {
  const ActivityForm({
    super.key,
    required this.kind,
    required this.projects,
    required this.raisedBy,
    this.initial,
  });

  final ActivityKind kind;

  /// The projects a new activity can go on; one means it is fixed. An
  /// existing activity stays on its project.
  final List<ActivityProject> projects;

  /// Who a new activity is saved as raised by.
  final RaisedBy raisedBy;
  final ClientActivity? initial;

  @override
  State<ActivityForm> createState() => _ActivityFormState();
}

class _ActivityFormState extends State<ActivityForm> {
  late final ClientActivity? _initial = widget.initial;
  late String _projectId = _initial?.projectId ?? widget.projects.first.id;
  late final _title = TextEditingController(text: _initial?.title);
  late final _description = TextEditingController(text: _initial?.description);
  late ActivityStatus _status = _initial?.status ?? ActivityStatus.pending;
  late final _fields = ActivityKindValues.from(_initial);

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    _fields.dispose();
    super.dispose();
  }

  String? _validateEnd(String? end) =>
      !_fields.endsSameDay ||
          TimeText.minutesOf(end ?? '') > TimeText.minutesOf(_fields.time.text)
      ? null
      : 'End must be after start';

  ClientActivity _build() => buildActivity(
    kind: widget.kind,
    id: _initial?.id ?? '',
    projectId: _projectId,
    title: _title.text.trim(),
    description: _description.text.trim(),
    status: _status,
    raisedBy: _initial?.raisedBy ?? widget.raisedBy,
    values: _fields,
  );

  @override
  Widget build(BuildContext context) {
    return SheetForm<ClientActivity>(
      onSave: _build,
      fields: [
        if (widget.projects.isNotEmpty)
          AppDropdownField<String>(
            label: 'Project',
            value: _projectId,
            options: [for (final p in widget.projects) (p.id, p.name)],
            onChanged: widget.projects.length > 1
                ? (id) => setState(() => _projectId = id)
                : null,
          ),
        AppTextField(
          label: 'Title',
          controller: _title,
          validator: requiredField('Title'),
        ),
        AppTextField(label: 'Description (optional)', controller: _description),
        AppDropdownField<ActivityStatus>(
          label: 'Status',
          value: _status,
          options: [for (final s in ActivityStatus.values) (s, s.label)],
          onChanged: (status) => setState(() => _status = status),
        ),
        ActivityKindFields(
          kind: widget.kind,
          values: _fields,
          validateEnd: _validateEnd,
          onChanged: () => setState(() {}),
        ),
      ],
    );
  }
}
