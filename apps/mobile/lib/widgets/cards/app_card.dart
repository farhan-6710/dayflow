import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/theme/app_palette.dart';
import 'package:dayflow/theme/surfaces.dart';
import 'package:dayflow/widgets/cards/shine_border.dart';
import 'package:material_ui/material_ui.dart';

/// The standard raised surface: a thin border that
/// catches the light, a soft shadow, 16 radius.
class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.padding = EdgeInsets.zero,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return ShineBorder(
      child: Container(
        padding: padding,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: palette.card,
          borderRadius: BorderRadius.circular(AppRadius.card),
          boxShadow: cardShadow(palette),
        ),
        // A see-through Material, so taps on rows inside show their ink.
        child: Material(type: MaterialType.transparency, child: child),
      ),
    );
  }
}
