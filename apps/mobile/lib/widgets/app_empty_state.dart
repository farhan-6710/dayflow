import 'package:material_ui/material_ui.dart';

import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/theme/app_text_styles.dart';
import 'package:dayflow/theme/app_palette.dart';

/// Shown in place of a list when nothing matches.
class AppEmptyState extends StatelessWidget {
  const AppEmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
  });

  final IconData icon;
  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Padding(
      padding: const EdgeInsets.symmetric(
        vertical: AppSpace.xxl,
        horizontal: AppSpace.lg,
      ),
      child: Column(
        spacing: AppSpace.sm,
        children: [
          Icon(icon, size: 36, color: palette.mutedForeground),
          Text(
            title,
            style: AppTextStyles.cardTitle.copyWith(color: palette.foreground),
          ),
          Text(
            message,
            textAlign: TextAlign.center,
            style: AppTextStyles.bodySmall.copyWith(
              color: palette.mutedForeground,
            ),
          ),
        ],
      ),
    );
  }
}
