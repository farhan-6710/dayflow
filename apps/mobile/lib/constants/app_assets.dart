import 'dart:ui' show Brightness;

/// Paths of the bundled images (declared in `pubspec.yaml`).
abstract final class AppAssets {
  static const logoLight = 'images/brand/logo-light-icon.png';
  static const logoDark = 'images/brand/logo-dark-icon.png';

  /// Cut from the reference image, so a little soft. Replace with final art when available.
  static const heroPlant = 'images/illustrations/hero-plant-cup.png';
  static const authLight =
      'images/illustrations/illo-auth-workspace-light.webp';
  static const authDark = 'images/illustrations/illo-auth-workspace-dark.webp';

  /// The logo that reads on the current theme's background.
  static String logoFor(Brightness brightness) =>
      brightness == Brightness.dark ? logoDark : logoLight;

  /// The sign-in illustration for the current theme.
  static String authFor(Brightness brightness) =>
      brightness == Brightness.dark ? authDark : authLight;
}
