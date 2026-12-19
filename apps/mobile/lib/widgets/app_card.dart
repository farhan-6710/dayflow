import 'package:material_ui/material_ui.dart';

import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/theme/app_palette.dart';

/// The standard raised surface: thin border, soft shadow, 16 radius.
class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.padding = EdgeInsets.zero,
    this.tint,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;

  /// Colours the card lightly, such as with the colour of a project.
  final Color? tint;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Container(
      padding: padding,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: Color.alphaBlend(
          tint?.withValues(alpha: 0.12) ?? Colors.transparent,
          palette.card,
        ),
        borderRadius: BorderRadius.circular(AppRadius.card),
        border: Border.all(
          color: tint?.withValues(alpha: 0.3) ?? palette.border,
        ),
        boxShadow: AppShadows.card,
      ),
      // A see-through Material, so taps on rows inside show their ink.
      child: Material(type: MaterialType.transparency, child: child),
    );
  }
}
