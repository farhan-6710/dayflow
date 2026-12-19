import 'package:material_ui/material_ui.dart';

import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/theme/app_palette.dart';
import 'package:dayflow/theme/app_text_styles.dart';
import 'package:dayflow/widgets/app_icon.dart';

/// One row of the menu: an icon tile, a label, and an optional line under it.
/// The open page gets a soft background and a dark tile.
class MenuRow extends StatelessWidget {
  const MenuRow({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.note,
    this.trailing,
    this.isSelected = false,
  });

  /// From `AppIcons`.
  final String icon;
  final String label;
  final VoidCallback onTap;

  /// What is going on there, such as "3 left today".
  final String? note;
  final Widget? trailing;
  final bool isSelected;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final note = this.note;
    return Semantics(
      button: true,
      selected: isSelected,
      child: Material(
        color: isSelected
            ? palette.secondary.withValues(alpha: 0.6)
            : Colors.transparent,
        borderRadius: BorderRadius.circular(AppRadius.card),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(AppSpace.sm),
            child: Row(
              spacing: AppSpace.md,
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: isSelected ? palette.primary : palette.background,
                    borderRadius: BorderRadius.circular(AppRadius.control),
                  ),
                  child: Center(
                    child: AppIcon(
                      icon,
                      size: 20,
                      color: isSelected
                          ? palette.primaryForeground
                          : palette.foreground,
                    ),
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        label,
                        style: AppTextStyles.body.copyWith(
                          color: palette.foreground,
                        ),
                      ),
                      if (note != null)
                        Text(
                          note,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.caption.copyWith(
                            color: palette.mutedForeground,
                          ),
                        ),
                    ],
                  ),
                ),
                ?trailing,
              ],
            ),
          ),
        ),
      ),
    );
  }
}
