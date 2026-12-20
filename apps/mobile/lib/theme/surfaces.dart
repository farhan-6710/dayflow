import 'package:material_ui/material_ui.dart';

import 'package:dayflow/theme/app_colors.dart';
import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/theme/app_palette.dart';

// How surfaces catch the light, the same as on web (`buttons.css`, `shadow-card`).

/// Orange to amber. Only for thin shapes, never behind small text.
const brandGradient = LinearGradient(
  begin: Alignment.bottomLeft,
  end: Alignment.topRight,
  colors: [AppColors.brand, AppColors.amber],
);

/// Lifts a card slightly off the page.
List<BoxShadow> cardShadow(AppPalette p) => [
  BoxShadow(
    color: p.shadow,
    blurRadius: 14,
    spreadRadius: -2,
    offset: const Offset(0, 4),
  ),
];

const _light = Color(0x1AFFFFFF);
const _shade = Color(0x1A000000);

/// A raised surface in the colour [face]: lighter on top and darker at the
/// bottom, without a shadow.
BoxDecoration raisedDecoration(Color face, double radius) => BoxDecoration(
  gradient: LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color.alphaBlend(_light, face), Color.alphaBlend(_shade, face)],
  ),
  borderRadius: BorderRadius.circular(radius),
);

/// The same light on the main buttons, whatever their colour. Pressed, the
/// light turns around, so the button sinks.
final raisedButton = _lit(_light, _shade);

/// Quieter, for the light buttons, so they stay behind the main ones.
final quietButton = _lit(const Color(0x14FFFFFF), const Color(0x0A000000));

ButtonLayerBuilder _lit(Color light, Color shade) => (_, states, child) {
  final isDown = states.contains(WidgetState.pressed);
  final isOff = states.contains(WidgetState.disabled);
  return DecoratedBox(
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(AppRadius.control),
      gradient: isOff
          ? null
          : LinearGradient(
              begin: isDown ? Alignment.bottomCenter : Alignment.topCenter,
              end: isDown ? Alignment.topCenter : Alignment.bottomCenter,
              colors: [light, shade],
            ),
    ),
    child: child,
  );
};
