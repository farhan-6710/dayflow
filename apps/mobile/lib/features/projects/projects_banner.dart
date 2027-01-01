import 'package:dayflow/constants/project_colors.dart';
import 'package:dayflow/data/app_data_scope.dart';
import 'package:dayflow/models/project.dart';
import 'package:dayflow/theme/app_palette.dart';
import 'package:dayflow/widgets/page/page_banner.dart';
import 'package:material_ui/material_ui.dart';

/// The banner of Projects: how many are active, and for how many clients,
/// beside the colours of the projects that changed last.
class ProjectsBanner extends StatelessWidget {
  const ProjectsBanner({super.key});

  static String _summary(List<Project>? projects) {
    if (projects == null) return '';
    final active = projects.where((project) => project.isActive);
    final clients = {for (final project in active) ?project.clientId}.length;
    final noun = clients == 1 ? 'client' : 'clients';
    return '${active.length} active, for $clients $noun';
  }

  @override
  Widget build(BuildContext context) {
    final projects = AppDataScope.of(context).projects;
    return PageBanner(
      child: ListenableBuilder(
        listenable: projects,
        builder: (context, _) => BannerTitle(
          title: 'Projects',
          summary: _summary(projects.data),
          trailing: _Colours(projects: projects.data ?? const []),
        ),
      ),
    );
  }
}

/// Overlapping circles in the colours of a few projects.
class _Colours extends StatelessWidget {
  const _Colours({required this.projects});

  static const _max = 4;
  static const double _size = 40;
  static const double _step = 26;

  final List<Project> projects;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final sorted = [...projects]
      ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    final recent = sorted.take(_max).toList();
    if (recent.isEmpty) return const SizedBox(height: _size);
    return ExcludeSemantics(
      child: SizedBox(
        width: _size + _step * (recent.length - 1),
        height: _size,
        child: Stack(
          children: [
            for (final (index, project) in recent.indexed)
              Positioned(
                left: _step * index,
                child: Container(
                  width: _size,
                  height: _size,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: ProjectColors.of(project.colorHex, palette),
                    shape: BoxShape.circle,
                    border: Border.all(color: palette.card, width: 3),
                  ),
                  child: Text(
                    project.name.characters.first.toUpperCase(),
                    textScaler: TextScaler.noScaling,
                    style: TextStyle(
                      color: ProjectColors.on(project.colorHex, palette),
                      fontSize: 16,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
