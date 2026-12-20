import 'package:material_ui/material_ui.dart';

import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/theme/app_palette.dart';

// What opens above a page. A border, because a shadow does not show in the dark.

RoundedRectangleBorder _shape(AppPalette p, double radius) =>
    RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(radius),
      side: BorderSide(color: p.border),
    );

DialogThemeData dialogThemeOf(AppPalette p) => DialogThemeData(
  backgroundColor: p.card,
  surfaceTintColor: Colors.transparent,
  shape: _shape(p, AppRadius.card),
);

/// The chosen day is orange, as in the calendar of Tasks.
DatePickerThemeData datePickerThemeOf(AppPalette p) => DatePickerThemeData(
  dayBackgroundColor: whenOn(p.brand),
  dayForegroundColor: whenOn(p.onBrand),
  todayBackgroundColor: whenOn(p.brand),
  todayForegroundColor: whenOn(p.onBrand),
);

/// [color] for a switch, box or day that is on. Off keeps Material's quiet look.
WidgetStateProperty<Color?> whenOn(Color color) =>
    WidgetStateProperty.resolveWith(
      (states) => states.contains(WidgetState.selected) ? color : null,
    );
