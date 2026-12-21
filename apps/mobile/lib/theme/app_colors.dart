// Generated from shared/brand/theme.json by apps/web/client/scripts/generate-theme-dart.mjs. Do not edit.
// dart format off

import 'package:material_ui/material_ui.dart';

import 'package:dayflow/theme/app_palette.dart';

/// The values of both themes. Edit shared/brand/theme.json, then run bun run theme:generate.
abstract final class AppColors {
  /// Our orange, the same in both themes, and where its gradient ends.
  static const brand = Color(0xFFB95836);
  static const amber = Color(0xFFE9A15B);

  static const light = AppPalette(
    background: Color(0xFFE9E4D8),
    foreground: Color(0xFF1E1E1E),
    card: Color(0xFFF4EFE4),
    raised: Color(0xFFF0ECE2),
    field: Color(0xFFE9E4D8),
    primary: Color(0xFF2E2E2E),
    primaryForeground: Color(0xFFE6E4D7),
    muted: Color(0xFFCFC8B8),
    mutedForeground: Color(0xFF5E5A52),
    border: Color(0xFFD2CBBB),
    shine: Color(0xB3C0C0C0),
    shadow: Color(0x14000000),
    brand: Color(0xFFB95836),
    onBrand: Color(0xFFFFFFFF),
    brandText: Color(0xFF9C4526),
    brandTextEnd: Color(0xFFB95836),
    brandSoft: Color(0xFFF5DFD4),
    success: Color(0xFF21763C),
    successText: Color(0xFF0B5D2A),
    destructive: Color(0xFFDC2626),
  );

  static const dark = AppPalette(
    background: Color(0xFF131313),
    foreground: Color(0xFFE8E3DA),
    card: Color(0xFF1A1A1A),
    raised: Color(0xFF222222),
    field: Color(0xFF212121),
    primary: Color(0xFFD1CFC0),
    primaryForeground: Color(0xFF363636),
    muted: Color(0xFF2A2A2A),
    mutedForeground: Color(0xFF8E8A83),
    border: Color(0xFF2C2C2C),
    shine: Color(0x16E8E3DA),
    shadow: Color(0xCC000000),
    brand: Color(0xFFB95836),
    onBrand: Color(0xFFFFFFFF),
    brandText: Color(0xFFCF6F4C),
    brandTextEnd: Color(0xFFE9A15B),
    brandSoft: Color(0xFF2A1C16),
    success: Color(0xFF3A714B),
    successText: Color(0xFF88C999),
    destructive: Color(0xFFEF4444),
  );
}
