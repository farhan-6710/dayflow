import 'package:dayflow/models/activity_options.dart';
import 'package:dayflow/models/app_portal.dart';
import 'package:dayflow/models/client_activity.dart';
import 'package:dayflow/services/activity_service.dart';
import 'package:dayflow/widgets/forms/app_dropdown_field.dart';
import 'package:dayflow/widgets/forms/app_text_field.dart';
import 'package:dayflow/widgets/forms/date_field.dart';
import 'package:dayflow/widgets/forms/sheet_form.dart';
import 'package:dayflow/widgets/forms/time_field.dart';
import 'package:material_ui/material_ui.dart';

/// Adds a client task to a project, or edits [task].
class ActivityTaskForm extends StatefulWidget {
  const ActivityTaskForm({
    super.key,
    required this.projectId,
    this.side = AppPortal.workspace,
    this.task,
    required this.onSaved,
  });

  final String projectId;

  /// Who adds it.
  final AppPortal side;
  final ActivityTask? task;

  /// Loads the activities again.
  final Future<void> Function() onSaved;

  @override
  State<ActivityTaskForm> createState() => _ActivityTaskFormState();
}

class _ActivityTaskFormState extends State<ActivityTaskForm> {
  late final _title = TextEditingController(text: widget.task?.title);
  late final _description = TextEditingController(
    text: widget.task?.description,
  );
  late DateTime _date = widget.task?.date ?? DateUtils.dateOnly(DateTime.now());
  late final _time = TextEditingController(
    text: widget.task?.time ?? '10:00 AM',
  );
  late ActivityStatus _status = widget.task?.status ?? ActivityStatus.pending;
  late ActivityPriority _priority =
      widget.task?.priority ?? ActivityPriority.medium;

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    _time.dispose();
    super.dispose();
  }

  Future<String> _save() async {
    final isNew = widget.task == null;
    final task = ActivityTask(
      id: widget.task?.id ?? '',
      projectId: widget.projectId,
      isFromClient: widget.side.isClient,
      title: _title.text.trim(),
      description: _description.text.trim(),
      status: _status,
      date: _date,
      time: _time.text,
      priority: _priority,
    );
    if (isNew) {
      await createActivity(task);
    } else {
      await updateActivity(task);
    }
    await widget.onSaved();
    return isNew ? 'Task added' : 'Task updated';
  }

  @override
  Widget build(BuildContext context) {
    return SheetForm(
      itemName: 'task',
      isNew: widget.task == null,
      onSave: _save,
      fields: [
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
        DateField(
          label: 'Due date',
          date: _date,
          onChanged: (date) => setState(() => _date = date),
        ),
        TimeField(label: 'Due time', controller: _time),
        AppDropdownField<ActivityPriority>(
          label: 'Priority',
          value: _priority,
          options: [for (final p in ActivityPriority.values) (p, p.label)],
          onChanged: (priority) => setState(() => _priority = priority),
        ),
      ],
    );
  }
}
