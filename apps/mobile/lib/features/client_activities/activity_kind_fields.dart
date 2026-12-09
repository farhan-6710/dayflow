import 'package:material_ui/material_ui.dart';

import 'package:dayflow/features/client_activities/activity_kind_values.dart';
import 'package:dayflow/models/client_activity.dart';
import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/widgets/app_dropdown_field.dart';
import 'package:dayflow/widgets/picker_fields.dart';

/// Task: due date, time and priority. Meeting: date, start, end and venue.
/// Call: date, start time and length.
class ActivityKindFields extends StatelessWidget {
  const ActivityKindFields({
    super.key,
    required this.kind,
    required this.values,
    required this.validateEnd,
    required this.onChanged,
  });

  final ActivityKind kind;
  final ActivityKindValues values;
  final FormFieldValidator<String> validateEnd;

  /// Tells the form to rebuild after a choice changed [values].
  final VoidCallback onChanged;

  static const _callLengths = [15, 30, 45, 60, 90];

  @override
  Widget build(BuildContext context) {
    final isTask = kind == ActivityKind.task;
    return Column(
      spacing: AppSpace.lg,
      children: [
        DateField(
          label: isTask ? 'Due date' : 'Date',
          date: values.date,
          controller: values.dateText,
          onChanged: (date) => values.date = date,
        ),
        TimeField(
          label: isTask ? 'Due time' : 'Start time',
          controller: values.time,
        ),
        ...switch (kind) {
          ActivityKind.task => [
            AppDropdownField<ActivityPriority>(
              label: 'Priority',
              value: values.priority,
              options: [for (final p in ActivityPriority.values) (p, p.label)],
              onChanged: (priority) {
                values.priority = priority;
                onChanged();
              },
            ),
          ],
          ActivityKind.meeting => [
            TimeField(
              label: 'End time',
              controller: values.endTime,
              validator: validateEnd,
            ),
            AppDropdownField<MeetingVenue>(
              label: 'Venue',
              value: values.venue,
              options: [for (final v in MeetingVenue.values) (v, v.label)],
              onChanged: (venue) {
                values.venue = venue;
                onChanged();
              },
            ),
          ],
          ActivityKind.call => [
            AppDropdownField<int>(
              label: 'Length',
              value: values.durationMinutes,
              options: [for (final m in _callLengths) (m, '$m minutes')],
              onChanged: (minutes) {
                values.durationMinutes = minutes;
                onChanged();
              },
            ),
          ],
        },
      ],
    );
  }
}
