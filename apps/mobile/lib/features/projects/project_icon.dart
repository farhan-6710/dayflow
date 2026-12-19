import 'package:material_ui/material_ui.dart';

import 'package:dayflow/constants/app_icons.dart';
import 'package:dayflow/models/project.dart';
import 'package:dayflow/widgets/app_icon.dart';

/// A project's colour with the folder in it.
class ProjectIcon extends StatelessWidget {
  const ProjectIcon({super.key, required this.project, this.size = 40});

  final Project project;
  final double size;

  @override
  Widget build(BuildContext context) => CircleAvatar(
    radius: size / 2,
    backgroundColor: project.color,
    child: AppIcon(AppIcons.projects, size: size / 2, color: Colors.white),
  );
}
