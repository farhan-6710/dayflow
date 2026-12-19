import 'package:material_ui/material_ui.dart';

import 'package:dayflow/data/query.dart';
import 'package:dayflow/models/client_activity.dart';
import 'package:dayflow/models/project.dart';
import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/theme/app_palette.dart';
import 'package:dayflow/theme/app_text_styles.dart';
import 'package:dayflow/utils/date_formatters.dart';
import 'package:dayflow/widgets/app_card.dart';
import 'package:dayflow/widgets/app_section_header.dart';
import 'package:dayflow/widgets/load_view.dart';

/// The Overview tab: the project's details, with its open and completed
/// activities when it is for a client.
class ProjectOverview extends StatelessWidget {
  const ProjectOverview({
    super.key,
    required this.project,
    required this.activities,
  });

  final Project project;
  final Query<List<ClientActivity>> activities;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(AppSpace.lg),
      child: Column(
        spacing: AppSpace.md,
        children: [
          const AppSectionHeader(title: 'Details'),
          _DetailRow(
            icon: Icons.toggle_on_outlined,
            label: 'Status',
            value: project.isActive ? 'Active' : 'Inactive',
          ),
          _DetailRow(
            icon: Icons.group_outlined,
            label: 'Project for',
            value: project.clientName,
          ),
          if (project.clientId != null)
            LoadView(
              queries: [activities],
              builder: (context) => Column(
                spacing: AppSpace.md,
                children: [
                  _DetailRow(
                    icon: Icons.checklist_rounded,
                    label: 'Client tasks',
                    value: _count(activities.data!.whereType<ActivityTask>()),
                  ),
                  _DetailRow(
                    icon: Icons.videocam_outlined,
                    label: 'Meetings',
                    value: _count(
                      activities.data!.whereType<ActivityMeeting>(),
                    ),
                  ),
                ],
              ),
            ),
          _DetailRow(
            icon: Icons.event_outlined,
            label: 'Created',
            value: DateFormatters.mediumDate(project.createdAt),
          ),
          _DetailRow(
            icon: Icons.schedule_rounded,
            label: 'Last updated',
            value: DateFormatters.mediumDate(project.updatedAt),
          ),
        ],
      ),
    );
  }

  static String _count(Iterable<ClientActivity> activities) {
    final open = activities.where((activity) => activity.isOpen).length;
    return '$open open, ${activities.length - open} completed';
  }
}

/// One detail: an icon, its label, and the value on the right.
class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSpace.md,
      children: [
        Icon(icon, size: 20, color: palette.mutedForeground),
        Text(
          label,
          style: AppTextStyles.label.copyWith(color: palette.mutedForeground),
        ),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: AppTextStyles.body.copyWith(color: palette.foreground),
          ),
        ),
      ],
    );
  }
}
