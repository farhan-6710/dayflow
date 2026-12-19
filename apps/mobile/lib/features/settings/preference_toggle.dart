import 'package:material_ui/material_ui.dart';

import 'package:dayflow/theme/app_palette.dart';
import 'package:dayflow/theme/app_text_styles.dart';

/// A labelled switch with a short description.
class PreferenceToggle extends StatelessWidget {
  const PreferenceToggle({
    super.key,
    required this.label,
    required this.description,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final String description;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return SwitchListTile(
      value: value,
      onChanged: onChanged,
      contentPadding: EdgeInsets.zero,
      visualDensity: const VisualDensity(vertical: -3),
      activeThumbColor: palette.primaryForeground,
      activeTrackColor: palette.primary,
      title: Text(
        label,
        style: AppTextStyles.body.copyWith(color: palette.foreground),
      ),
      subtitle: Text(
        description,
        style: AppTextStyles.bodySmall.copyWith(color: palette.mutedForeground),
      ),
    );
  }
}
