import 'package:material_ui/material_ui.dart';

import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/theme/app_palette.dart';
import 'package:dayflow/theme/app_text_styles.dart';
import 'package:dayflow/widgets/app_card.dart';
import 'package:dayflow/widgets/app_section_header.dart';

/// One shortcut on Account. The app builds them, since they switch tabs.
typedef QuickLink = ({
  String label,
  IconData icon,
  void Function(BuildContext context) onTap,
});

/// Shortcuts to the main pages of the portal.
class QuickLinksCard extends StatelessWidget {
  const QuickLinksCard({super.key, required this.links});

  final List<QuickLink> links;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return AppCard(
      padding: const EdgeInsets.all(AppSpace.lg),
      child: Column(
        children: [
          const AppSectionHeader(title: 'Quick links'),
          for (final link in links)
            ListTile(
              onTap: () => link.onTap(context),
              contentPadding: EdgeInsets.zero,
              leading: Icon(link.icon, color: palette.foreground),
              title: Text(
                link.label,
                style: AppTextStyles.body.copyWith(color: palette.foreground),
              ),
              trailing: Icon(
                Icons.chevron_right_rounded,
                color: palette.foreground,
              ),
            ),
        ],
      ),
    );
  }
}
