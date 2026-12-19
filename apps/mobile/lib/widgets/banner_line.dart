import 'package:material_ui/material_ui.dart';

import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/theme/app_palette.dart';
import 'package:dayflow/theme/app_text_styles.dart';

/// One line on the banner in a lighter tile: a coral label, what it is, and
/// when.
class BannerLine extends StatelessWidget {
  const BannerLine({
    super.key,
    required this.label,
    required this.text,
    this.time = '',
  });

  final String label;
  final String text;
  final String time;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final style = AppTextStyles.body.copyWith(color: palette.foreground);
    return Container(
      padding: const EdgeInsets.all(AppSpace.md),
      decoration: BoxDecoration(
        color: palette.foreground.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(AppRadius.control),
      ),
      child: Row(
        spacing: AppSpace.sm,
        children: [
          Text(
            label,
            style: AppTextStyles.bodySmall.copyWith(color: palette.chartAccent),
          ),
          Expanded(
            child: Text(text, overflow: TextOverflow.ellipsis, style: style),
          ),
          Text(time, style: style),
        ],
      ),
    );
  }
}
