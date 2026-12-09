import 'package:material_ui/material_ui.dart';

import 'package:dayflow/models/project.dart';
import 'package:dayflow/utils/date_formatters.dart';
import 'package:dayflow/widgets/details_panel.dart';

/// The project's Overview tab: its details.
class ProjectOverview extends StatelessWidget {
  const ProjectOverview({
    super.key,
    required this.project,
    required this.clientName,
  });

  final Project project;
  final String clientName;

  @override
  Widget build(BuildContext context) {
    return DetailsPanel(
      title: 'Project Details',
      rows: [
        (
          icon: Icons.toggle_on_outlined,
          label: 'Status',
          value: project.isActive ? 'Active' : 'Inactive',
        ),
        (icon: Icons.group_outlined, label: 'Client', value: clientName),
        (
          icon: Icons.event_outlined,
          label: 'Created',
          value: DateFormatters.mediumDate(project.createdAt),
        ),
        (
          icon: Icons.schedule_rounded,
          label: 'Last Updated',
          value: DateFormatters.mediumDate(project.updatedAt),
        ),
      ],
    );
  }
}
