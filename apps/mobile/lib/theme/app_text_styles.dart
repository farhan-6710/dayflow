import 'package:material_ui/material_ui.dart';

/// A compact scale: titles 15.5 to 21, text 13 to 15.5. Colours come from the theme.
/// Ovo and Young Serif have one weight, so nothing here sets a bold weight.
abstract final class AppTextStyles {
  static const _ovo = 'Ovo';
  static const _youngSerif = 'YoungSerif';

  /// Young Serif's default numbers dip below the line. The reference uses level ones.
  static const _lining = [FontFeature.liningFigures()];

  /// The name beside the logo.
  static const brand = TextStyle(
    fontFamily: _youngSerif,
    fontFeatures: _lining,
    fontSize: 23,
    height: 1.2,
  );

  /// The time on Home.
  static const clock = TextStyle(
    fontFamily: _youngSerif,
    fontFeatures: _lining,
    fontSize: 38,
    height: 1.15,
  );

  /// The large title on a page's banner.
  static const bannerTitle = TextStyle(
    fontFamily: _youngSerif,
    fontFeatures: _lining,
    fontSize: 27,
    height: 1.2,
  );
  static const pageTitle = TextStyle(
    fontFamily: _youngSerif,
    fontFeatures: _lining,
    fontSize: 19,
    height: 1.2,
  );
  static const sectionTitle = TextStyle(
    fontFamily: _youngSerif,
    fontFeatures: _lining,
    fontSize: 17,
    height: 1.25,
  );
  static const cardTitle = TextStyle(
    fontFamily: _youngSerif,
    fontFeatures: _lining,
    fontSize: 15.5,
    height: 1.25,
  );
  static const body = TextStyle(
    fontFamily: _ovo,
    letterSpacing: 0,
    fontSize: 15.5,
    height: 1.3,
  );

  /// What is typed to Flowy: a size up from [body], to fill its larger
  /// field. Even leading keeps the line in the middle of the field.
  static const chatInput = TextStyle(
    fontFamily: _ovo,
    letterSpacing: 0,
    fontSize: 17,
    height: 1.3,
    leadingDistribution: TextLeadingDistribution.even,
  );

  /// Secondary lines in rows and cards: contacts, descriptions, labels.
  static const label = TextStyle(
    fontFamily: _ovo,
    letterSpacing: 0,
    fontSize: 14.5,
    height: 1.3,
  );
  static const bodySmall = TextStyle(
    fontFamily: _ovo,
    letterSpacing: 0,
    fontSize: 14,
    height: 1.3,
  );
  static const caption = TextStyle(
    fontFamily: _ovo,
    letterSpacing: 0,
    fontSize: 13,
    height: 1.25,
  );
  static const navLabel = TextStyle(
    fontFamily: _ovo,
    letterSpacing: 0,
    fontSize: 11.5,
    height: 1.2,
  );
}
