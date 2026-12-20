import 'package:material_ui/material_ui.dart';

/// Every DayFlow colour token, attached to the theme as an extension. Both
/// themes fill in the same names, so a widget never asks which one is on.
/// Widgets read them through `context.palette`; the values are in `app_colors.dart`.
class AppPalette extends ThemeExtension<AppPalette> {
  const AppPalette({
    required this.background,
    required this.foreground,
    required this.card,
    required this.raised,
    required this.field,
    required this.primary,
    required this.primaryForeground,
    required this.secondary,
    required this.mutedForeground,
    required this.border,
    required this.shine,
    required this.shadow,
    required this.brand,
    required this.onBrand,
    required this.brandText,
    required this.brandTextEnd,
    required this.brandSoft,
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

  /// The face of quiet buttons and menus, and the inside of a text field.
  final Color raised;
  final Color field;

  /// Main buttons, chosen weekdays and the icon of what is up next.
  final Color primary;
  final Color primaryForeground;

  /// Quiet fills.
  final Color secondary;

  /// Small and secondary text.
  final Color mutedForeground;
  final Color border;

  /// The light on the edge of a card, and the shadow under it.
  final Color shine;
  final Color shadow;

  /// Our orange: the chosen day, the `+`. The same in both themes.
  final Color brand;

  /// Text and icons on `brand`.
  final Color onBrand;

  /// Orange that reads as small text.
  final Color brandText;

  /// Where large text in the orange gradient ends (`BrandText`).
  final Color brandTextEnd;

  /// An orange tint. Only behind a chip.
  final Color brandSoft;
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
      raised: mix(raised, other.raised),
      field: mix(field, other.field),
      primary: mix(primary, other.primary),
      primaryForeground: mix(primaryForeground, other.primaryForeground),
      secondary: mix(secondary, other.secondary),
      mutedForeground: mix(mutedForeground, other.mutedForeground),
      border: mix(border, other.border),
      shine: mix(shine, other.shine),
      shadow: mix(shadow, other.shadow),
      brand: mix(brand, other.brand),
      onBrand: mix(onBrand, other.onBrand),
      brandText: mix(brandText, other.brandText),
      brandTextEnd: mix(brandTextEnd, other.brandTextEnd),
      brandSoft: mix(brandSoft, other.brandSoft),
      success: mix(success, other.success),
      successText: mix(successText, other.successText),
      destructive: mix(destructive, other.destructive),
    );
  }
}

extension AppPaletteContext on BuildContext {
  AppPalette get palette => Theme.of(this).extension<AppPalette>()!;
}
