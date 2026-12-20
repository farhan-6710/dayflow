import 'package:material_ui/material_ui.dart';

import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/theme/app_palette.dart';
import 'package:dayflow/theme/app_text_styles.dart';

/// The top of a `SectionCard`: the title, a line that sums the card up, and an
/// optional button on the right.
class CardHeading extends StatelessWidget {
  const CardHeading({
    super.key,
    required this.title,
    required this.summary,
    this.trailing,
  });

  final String title;
  final String summary;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpace.lg,
        AppSpace.md,
        AppSpace.sm,
        AppSpace.sm,
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTextStyles.pageTitle.copyWith(
                    color: palette.foreground,
                  ),
                ),
                Text(
                  summary,
                  style: AppTextStyles.bodySmall.copyWith(
                    color: palette.mutedForeground,
                  ),
                ),
              ],
            ),
          ),
          ?trailing,
        ],
      ),
    );
  }
}
