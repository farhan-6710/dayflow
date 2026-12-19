import 'package:material_ui/material_ui.dart';

import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/theme/app_palette.dart';

// What opens above a page. A border, because a shadow does not show in the dark.

RoundedRectangleBorder _shape(AppPalette p, double radius) =>
    RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(radius),
      side: BorderSide(color: p.border),
    );

PopupMenuThemeData popupMenuThemeOf(AppPalette p) => PopupMenuThemeData(
  color: p.card,
  surfaceTintColor: Colors.transparent,
  shape: _shape(p, AppRadius.control),
);

DialogThemeData dialogThemeOf(AppPalette p) => DialogThemeData(
  backgroundColor: p.card,
  surfaceTintColor: Colors.transparent,
  shape: _shape(p, AppRadius.card),
);

/// The chosen day is coral, as in the calendar of Tasks.
DatePickerThemeData datePickerThemeOf(AppPalette p) => DatePickerThemeData(
  dayBackgroundColor: whenOn(p.accent),
  dayForegroundColor: whenOn(p.onAccent),
  todayBackgroundColor: whenOn(p.accent),
  todayForegroundColor: whenOn(p.onAccent),
);

/// [color] for a switch, box or day that is on. Off keeps Material's quiet look.
WidgetStateProperty<Color?> whenOn(Color color) =>
    WidgetStateProperty.resolveWith(
      (states) => states.contains(WidgetState.selected) ? color : null,
    );
