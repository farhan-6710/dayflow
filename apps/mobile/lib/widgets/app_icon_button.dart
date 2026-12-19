import 'package:material_ui/material_ui.dart';

import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/theme/app_palette.dart';

/// A plain icon with a full-size tap area and a screen reader label.
class AppIconButton extends StatelessWidget {
  const AppIconButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onPressed,
    this.size = 24,
  });

  final IconData icon;
  final String label;
  final VoidCallback onPressed;
  final double size;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: onPressed,
      tooltip: label,
      iconSize: size,
      color: context.palette.foreground,
      constraints: const BoxConstraints.tightFor(
        width: AppSizes.tapTarget,
        height: AppSizes.tapTarget,
      ),
      padding: EdgeInsets.zero,
      icon: Icon(icon),
    );
  }
}

/// The coral `+` of a card: its main action.
class AppAddButton extends StatelessWidget {
  const AppAddButton({super.key, required this.label, required this.onPressed});

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      // Its own button for screen readers, not a part of the card around it
      container: true,
      button: true,
      label: label,
      child: InkResponse(
        onTap: onPressed,
        radius: AppSizes.tapTarget / 2,
        child: SizedBox.square(
          dimension: AppSizes.tapTarget,
          child: Center(
            child: Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: context.palette.accent,
                borderRadius: BorderRadius.circular(11),
              ),
              child: Icon(
                Icons.add_rounded,
                color: context.palette.onAccent,
                size: 24,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
