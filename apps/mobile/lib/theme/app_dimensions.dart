import 'package:material_ui/material_ui.dart';

/// Spacing scale and shapes used across the app.
abstract final class AppSpace {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 20;
  static const double xxl = 24;
  static const double page = 16;

  /// The widest the content of a page gets.
  static const double _maxContent = 960;

  /// The space beside the content of a page. On a tablet it grows, so the
  /// content stays readable instead of running edge to edge.
  static double sideOf(BuildContext context) {
    final spare = MediaQuery.sizeOf(context).width - _maxContent;
    return spare > page * 2 ? spare / 2 : page;
  }
}

abstract final class AppRadius {
  static const double banner = 24;
  static const double tile = 18;
  static const double card = 16;
  static const double control = 12;
  static const double pill = 999;
}

abstract final class AppSizes {
  /// The smallest tap area for any control.
  static const double tapTarget = 48;
  static const double navItem = 60;
}
