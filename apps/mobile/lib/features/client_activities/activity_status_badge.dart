import 'package:material_ui/material_ui.dart';

import 'package:dayflow/models/client_activity.dart';
import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/theme/app_palette.dart';
import 'package:dayflow/theme/app_text_styles.dart';
import 'package:dayflow/widgets/status_colors.dart';

/// Pending (muted), In progress (coral) or Completed (green), always with
/// its name.
class ActivityStatusBadge extends StatelessWidget {
  const ActivityStatusBadge({super.key, required this.status});

  final ActivityStatus status;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final dot = activityStatusColor(status, palette);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppRadius.pill),
        border: Border.all(color: palette.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 6,
        children: [
          Container(
            width: 7,
            height: 7,
            decoration: BoxDecoration(color: dot, shape: BoxShape.circle),
          ),
          Text(
            status.label,
            style: AppTextStyles.caption.copyWith(color: palette.foreground),
          ),
        ],
      ),
    );
  }
}
