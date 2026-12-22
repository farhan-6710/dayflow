import 'package:material_ui/material_ui.dart';

import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/theme/app_palette.dart';
import 'package:dayflow/theme/app_text_styles.dart';

/// One row of a dropdown. Tapping it closes the dropdown with [value].
class DropdownRow<T> extends StatelessWidget {
  const DropdownRow({
    super.key,
    required this.label,
    required this.value,
    this.icon,
    this.isSelected = false,
    this.isDanger = false,
  });

  final String label;
  final T value;
  final IconData? icon;

  /// The choice that is on now.
  final bool isSelected;

  /// Red, for a delete.
  final bool isDanger;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final color = isDanger ? palette.destructive : palette.foreground;
    final radius = BorderRadius.circular(10);
    return Semantics(
      button: true,
      selected: isSelected,
      child: Material(
        color: isSelected ? palette.background : Colors.transparent,
        borderRadius: radius,
        child: InkWell(
          borderRadius: radius,
          onTap: () => Navigator.of(context).pop<T>(value),
          child: Container(
            constraints: const BoxConstraints(minHeight: AppSizes.tapTarget),
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpace.md,
              vertical: AppSpace.sm,
            ),
            child: Row(
              spacing: AppSpace.md,
              children: [
                if (icon != null) Icon(icon, size: 20, color: color),
                Expanded(
                  child: Text(
                    label,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.body.copyWith(color: color),
                  ),
                ),
                if (isSelected)
                  Icon(Icons.check_rounded, size: 20, color: palette.brandText),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
