import 'package:material_ui/material_ui.dart';

import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/theme/app_palette.dart';
import 'package:dayflow/theme/app_text_styles.dart';

/// One detail: an icon, its label, and the value on the right.
class DetailRow extends StatelessWidget {
  const DetailRow({
    super.key,
    required this.icon,
    required this.color,
    required this.label,
    required this.value,
  });

  final IconData icon;

  /// Of the icon: the project's.
  final Color color;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSpace.md,
      children: [
        Icon(icon, size: 20, color: color),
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
