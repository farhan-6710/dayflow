import 'package:material_ui/material_ui.dart';

/// Every DayFlow colour token, attached to the theme as an extension. Both
/// themes fill in the same names, so a widget never asks which one is on.
/// Widgets read them through `context.palette`; the values are in `app_colors.dart`.
class AppPalette extends ThemeExtension<AppPalette> {
  const AppPalette({
    required this.background,
    required this.foreground,
    required this.card,
    required this.primary,
    required this.primaryForeground,
    required this.secondary,
    required this.mutedForeground,
    required this.border,
    required this.accent,
    required this.onAccent,
    required this.accentText,
    required this.accentSoft,
    required this.success,
    required this.successText,
    required this.destructive,
  });

  /// The page.
  final Color background;

  /// Text and icons.
  final Color foreground;

  /// Cards, sheets, menus, dialogs and the bottom bar.
  final Color card;

  /// Main buttons and chosen weekdays.
  final Color primary;
  final Color primaryForeground;

  /// Quiet fills.
  final Color secondary;

  /// Small and secondary text.
  final Color mutedForeground;
  final Color border;

  /// The brand coral: the open page, the `+`. The same in both themes.
  final Color accent;

  /// Text and icons on `accent`. White is too faint there.
  final Color onAccent;

  /// Coral that reads as small text.
  final Color accentText;

  /// A coral tint. Only behind a chip.
  final Color accentSoft;
  final Color success;

  /// Green that reads as small text and dots.
  final Color successText;
  final Color destructive;

  // Required by ThemeExtension. Nothing overrides single tokens, so it returns itself.
  @override
  AppPalette copyWith() => this;

  // Blends every token, so a theme switch animates smoothly.
  @override
  AppPalette lerp(AppPalette? other, double t) {
    if (other == null) return this;
    Color mix(Color a, Color b) => Color.lerp(a, b, t)!;
    return AppPalette(
      background: mix(background, other.background),
      foreground: mix(foreground, other.foreground),
      card: mix(card, other.card),
      primary: mix(primary, other.primary),
      primaryForeground: mix(primaryForeground, other.primaryForeground),
      secondary: mix(secondary, other.secondary),
      mutedForeground: mix(mutedForeground, other.mutedForeground),
      border: mix(border, other.border),
      accent: mix(accent, other.accent),
      onAccent: mix(onAccent, other.onAccent),
      accentText: mix(accentText, other.accentText),
      accentSoft: mix(accentSoft, other.accentSoft),
      success: mix(success, other.success),
      successText: mix(successText, other.successText),
      destructive: mix(destructive, other.destructive),
    );
  }
}

extension AppPaletteContext on BuildContext {
  AppPalette get palette => Theme.of(this).extension<AppPalette>()!;
}
