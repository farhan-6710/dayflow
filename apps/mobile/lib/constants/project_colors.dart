import 'package:flutter/widgets.dart' show Color;

import 'package:dayflow/theme/app_palette.dart';

/// A project's colour is stored as `color_hex`, as on web (`avatarColors.js`).
abstract final class ProjectColors {
  /// Our charcoal button colour, which turns light in the dark theme.
  static const charcoal = '#2e2e2e';

  /// The colours a new project takes, in turn.
  static const presets = [
    '#2563eb',
    '#1d4ed8',
    '#0891b2',
    '#16a34a',
    '#ca8a04',
    '#dc2626',
    '#be123c',
    '#a855f7',
    '#7c3aed',
    '#78716c',
    '#334155',
    charcoal,
  ];

  /// The colour to show. Text that is no colour shows as charcoal.
  static Color of(String hex, AppPalette palette) {
    final value = hex.length == 7
        ? int.tryParse(hex.substring(1), radix: 16)
        : null;
    if (hex == charcoal || value == null) return palette.primary;
    return Color(0xFF000000 | value);
  }

  /// The letter or icon on that colour.
  static Color on(String hex, AppPalette palette) =>
      of(hex, palette) == palette.primary
      ? palette.primaryForeground
      : const Color(0xFFFFFFFF);
}
