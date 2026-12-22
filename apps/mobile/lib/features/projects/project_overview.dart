import 'package:dayflow/constants/project_colors.dart';
import 'package:dayflow/data/query.dart';
import 'package:dayflow/features/projects/detail_row.dart';
import 'package:dayflow/models/client_activity.dart';
import 'package:dayflow/models/project.dart';
import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/theme/app_palette.dart';
import 'package:dayflow/utils/date_formatters.dart';
import 'package:dayflow/widgets/cards/section_card.dart';
import 'package:dayflow/widgets/load_view.dart';
import 'package:material_ui/material_ui.dart';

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
    final color = ProjectColors.of(project.colorHex, context.palette);
    return SectionCard(
      title: 'Details',
      summary: 'Who it is for, and where it stands',
      bodyPadding: SectionCard.formPadding,
      children: [
        Column(
          spacing: AppSpace.md,
          children: [
            DetailRow(
              icon: Icons.toggle_on_rounded,
              color: color,
              label: 'Status',
              value: project.isActive ? 'Active' : 'Inactive',
            ),
            DetailRow(
              icon: Icons.people_outline_rounded,
              color: color,
              label: 'Project for',
              value: project.clientName,
            ),
            if (project.clientId != null)
              LoadView(
                queries: [activities],
                builder: (context) => Column(
                  spacing: AppSpace.md,
                  children: [
                    DetailRow(
                      icon: Icons.checklist_rounded,
                      color: color,
                      label: 'Client tasks',
                      value: _count(activities.data!.whereType<ActivityTask>()),
                    ),
                    DetailRow(
                      icon: Icons.videocam_rounded,
                      color: color,
                      label: 'Meetings',
                      value: _count(
                        activities.data!.whereType<ActivityMeeting>(),
                      ),
                    ),
                  ],
                ),
              ),
            DetailRow(
              icon: Icons.today_rounded,
              color: color,
              label: 'Created',
              value: DateFormatters.mediumDate(project.createdAt),
            ),
            DetailRow(
              icon: Icons.schedule_rounded,
              color: color,
              label: 'Last updated',
              value: DateFormatters.mediumDate(project.updatedAt),
            ),
          ],
        ),
      ],
    );
  }

  static String _count(Iterable<ClientActivity> activities) {
    final open = activities.where((activity) => activity.isOpen).length;
    return '$open open, ${activities.length - open} completed';
  }
}
