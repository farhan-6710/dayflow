import 'package:material_ui/material_ui.dart';

import 'package:dayflow/theme/app_palette.dart';

/// The values of both themes, from shared/brand/theme.json. There the coral is
/// called `brand` (`accent` here), `brand-foreground` (`onAccent`), `brand-text`
/// and `brand-soft`. This is the only file with theme hex values.
abstract final class AppColors {
  static const light = AppPalette(
    background: Color(0xFFE9E4D8),
    foreground: Color(0xFF1E1E1E),
    card: Color(0xFFF4EFE4),
    primary: Color(0xFF2E2E2E),
    primaryForeground: Color(0xFFE6E4D7),
    secondary: Color(0xFFD8D2C4),
    mutedForeground: Color(0xFF5E5A52),
    border: Color(0xFFD2CBBB),
    accent: Color(0xFFF26A4B),
    onAccent: Color(0xFF1E1E1E),
    accentText: Color(0xFFA83F0E),
    accentSoft: Color(0xFFF8DFD0),
    success: Color(0xFF21763C),
    successText: Color(0xFF0B5D2A),
    destructive: Color(0xFFDC2626),
  );

  static const dark = AppPalette(
    background: Color(0xFF141414),
    foreground: Color(0xFFE8E3DA),
    card: Color(0xFF1C1C1C),
    primary: Color(0xFFD1CFC0),
    primaryForeground: Color(0xFF363636),
    secondary: Color(0xFF2A2A2A),
    mutedForeground: Color(0xFF8E8A83),
    border: Color(0xFF2C2C2C),
    accent: Color(0xFFF26A4B),
    onAccent: Color(0xFF1E1E1E),
    accentText: Color(0xFFF26A4B),
    accentSoft: Color(0xFF3A2A23),
    success: Color(0xFF3A714B),
    successText: Color(0xFF88C999),
    destructive: Color(0xFFEF4444),
  );
}
