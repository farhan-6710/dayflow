import 'package:material_ui/material_ui.dart';

import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/theme/app_palette.dart';

/// The pale square behind a reminder's icon.
class ReminderIconTile extends StatelessWidget {
  const ReminderIconTile({super.key});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Container(
      width: 56,
      height: 56,
      decoration: BoxDecoration(
        color: palette.tileWarm,
        borderRadius: BorderRadius.circular(AppRadius.tile),
      ),
      child: Icon(
        Icons.notifications_none_rounded,
        size: 28,
        color: palette.foreground,
      ),
    );
  }
}
