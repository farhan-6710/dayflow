import 'package:material_ui/material_ui.dart';

import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/theme/app_palette.dart';
import 'package:dayflow/theme/app_text_styles.dart';
import 'package:dayflow/widgets/app_card.dart';
import 'package:dayflow/widgets/app_section_header.dart';

/// A Settings card: title, one line on what it does, then its controls.
class SettingsCard extends StatelessWidget {
  const SettingsCard({
    super.key,
    required this.title,
    required this.description,
    required this.children,
  });

  final String title;
  final String description;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(AppSpace.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppSpace.sm,
        children: [
          AppSectionHeader(title: title),
          Text(
            description,
            style: AppTextStyles.label.copyWith(
              color: context.palette.mutedForeground,
            ),
          ),
          ...children,
        ],
      ),
    );
  }
}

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
        style: AppTextStyles.caption.copyWith(color: palette.mutedForeground),
      ),
    );
  }
}
