import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/theme/app_palette.dart';
import 'package:dayflow/theme/app_text_styles.dart';
import 'package:material_ui/material_ui.dart';

/// One line on the banner in a tile in the colour of the page: an orange label, what it is, and
/// when.
class BannerInfoRow extends StatelessWidget {
  const BannerInfoRow({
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
        color: palette.background,
        borderRadius: BorderRadius.circular(AppRadius.control),
        border: Border.all(color: palette.border),
      ),
      child: Row(
        spacing: AppSpace.sm,
        children: [
          Text(
            label,
            style: AppTextStyles.bodySmall.copyWith(color: palette.brandText),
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
