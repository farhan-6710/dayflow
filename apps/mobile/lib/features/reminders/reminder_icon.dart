import 'package:material_ui/material_ui.dart';

import 'package:dayflow/constants/app_icons.dart';
import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/theme/app_palette.dart';
import 'package:dayflow/widgets/app_icon.dart';

/// The bell in a thin border, before a reminder.
class ReminderIcon extends StatelessWidget {
  const ReminderIcon({super.key});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Container(
      width: 36,
      height: 36,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        border: Border.all(color: palette.border),
        borderRadius: BorderRadius.circular(AppRadius.control),
      ),
      child: AppIcon(AppIcons.reminders, size: 20, color: palette.accentText),
    );
  }
}
