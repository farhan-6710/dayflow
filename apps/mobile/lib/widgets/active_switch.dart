import 'package:material_ui/material_ui.dart';

import 'package:dayflow/theme/app_palette.dart';
import 'package:dayflow/theme/app_text_styles.dart';

/// The Active on/off row in the project and client forms.
class ActiveSwitch extends StatelessWidget {
  const ActiveSwitch({super.key, required this.value, required this.onChanged});

  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return SwitchListTile(
      value: value,
      onChanged: onChanged,
      contentPadding: EdgeInsets.zero,
      activeThumbColor: palette.primaryForeground,
      activeTrackColor: palette.primary,
      title: Text(
        'Active',
        style: AppTextStyles.body.copyWith(color: palette.foreground),
      ),
    );
  }
}
