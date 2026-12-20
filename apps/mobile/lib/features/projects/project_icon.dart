import 'package:material_ui/material_ui.dart';

import 'package:dayflow/constants/app_icons.dart';
import 'package:dayflow/constants/project_colors.dart';
import 'package:dayflow/theme/app_palette.dart';
import 'package:dayflow/widgets/app_icon.dart';

/// A project's colour with the folder in it.
class ProjectIcon extends StatelessWidget {
  const ProjectIcon({super.key, required this.colorHex, this.size = 40});

  final String colorHex;
  final double size;

  @override
  Widget build(BuildContext context) => CircleAvatar(
    radius: size / 2,
    backgroundColor: ProjectColors.of(colorHex, context.palette),
    child: AppIcon(
      AppIcons.projects,
      size: size / 2,
      color: ProjectColors.on(colorHex, context.palette),
    ),
  );
}
