import 'dart:ui' show Brightness;

/// Paths of the bundled images (declared in `pubspec.yaml`).
abstract final class AppAssets {
  static const logoLight = 'images/brand/logo-light-icon.png';
  static const logoDark = 'images/brand/logo-dark-icon.png';

  /// A picture made for both themes: `illo-auth-workspace`, `illo-auth-client`
  /// and `illo-not-a-client`.
  static String pictureFor(String name, Brightness brightness) =>
      'images/illustrations/$name-${brightness.name}.webp';

  /// Faint waves behind the top of a page, see `BannerArt`.
  static const bannerWaves = 'images/illustrations/banner-waves.svg';

  /// The logo that reads on the current theme's background.
  static String logoFor(Brightness brightness) =>
      brightness == Brightness.dark ? logoDark : logoLight;
}
