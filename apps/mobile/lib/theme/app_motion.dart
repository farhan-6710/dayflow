import 'package:flutter/widgets.dart';

/// How every switch between tabs moves: the mark of the selected one slides to
/// the new one. The same speed as on web (`SlidingTabIndicator`).
abstract final class AppMotion {
  static const slideCurve = Cubic(0.22, 1, 0.36, 1);

  /// No motion when the phone asks for less of it.
  static Duration slideOf(BuildContext context) => _of(context, 250);

  /// What the new tab shows comes in after its mark (`TabFadeIn`).
  static Duration revealOf(BuildContext context) => _of(context, 400);

  static Duration _of(BuildContext context, int milliseconds) => Duration(
    milliseconds: MediaQuery.disableAnimationsOf(context) ? 0 : milliseconds,
  );
}
