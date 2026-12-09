import 'package:material_ui/material_ui.dart';

import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/theme/app_text_styles.dart';
import 'package:dayflow/theme/app_palette.dart';
import 'package:dayflow/widgets/app_card.dart';
import 'package:dayflow/widgets/app_section_header.dart';

/// A titled list of label and value rows: Weekly insights and Activity snapshot.
class StatListCard extends StatelessWidget {
  const StatListCard({super.key, required this.title, required this.rows});

  final String title;
  final List<(String, String)> rows;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return AppCard(
      padding: const EdgeInsets.all(AppSpace.lg),
      child: Column(
        children: [
          AppSectionHeader(title: title),
          const SizedBox(height: AppSpace.sm),
          for (final (label, value) in rows)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpace.sm),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      label,
                      style: AppTextStyles.label.copyWith(
                        color: palette.mutedForeground,
                      ),
                    ),
                  ),
                  Text(
                    value,
                    style: AppTextStyles.body.copyWith(
                      color: palette.foreground,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
