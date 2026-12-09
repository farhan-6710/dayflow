import 'package:material_ui/material_ui.dart';

import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/theme/app_palette.dart';
import 'package:dayflow/theme/app_text_styles.dart';

/// "+18%" on green going up, "-7%" on red going down; the arrow says which too.
class ChangeBadge extends StatelessWidget {
  const ChangeBadge({super.key, required this.percent});

  final int percent;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final isUp = percent >= 0;
    final color = isUp ? palette.insightUp : palette.insightDown;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: isUp ? palette.insightUpBg : palette.insightDownBg,
        borderRadius: BorderRadius.circular(AppRadius.pill),
        border: Border.all(
          color: isUp ? palette.insightUpBorder : palette.insightDownBorder,
        ),
      ),
      child: Row(
        spacing: AppSpace.xs,
        children: [
          Icon(
            isUp ? Icons.north_east_rounded : Icons.south_east_rounded,
            size: 14,
            color: color,
          ),
          Text(
            '${isUp ? '+' : ''}$percent%',
            style: AppTextStyles.bodySmall.copyWith(color: color),
          ),
        ],
      ),
    );
  }
}
