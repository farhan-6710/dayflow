import 'package:material_ui/material_ui.dart';

import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/theme/app_palette.dart';
import 'package:dayflow/theme/app_text_styles.dart';

/// Active (green) or Inactive (muted). The label says it, not just the colour.
class AppStatusChip extends StatelessWidget {
  const AppStatusChip({super.key, required this.isActive});

  final bool isActive;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: isActive ? palette.insightUpBg : palette.secondary,
        borderRadius: BorderRadius.circular(AppRadius.pill),
        border: Border.all(
          color: isActive ? palette.insightUpBorder : palette.border,
        ),
      ),
      child: Text(
        isActive ? 'Active' : 'Inactive',
        style: AppTextStyles.caption.copyWith(
          color: isActive ? palette.successText : palette.mutedForeground,
          fontSize: 13,
        ),
      ),
    );
  }
}
