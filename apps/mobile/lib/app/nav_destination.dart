import 'package:material_ui/material_ui.dart';

/// What the bottom bar and drawer need from a place in either portal.
abstract interface class NavDestination {
  String get tabLabel;
  String get drawerLabel;
  IconData get icon;

  /// The tab icon while selected; More swaps its lines for three dots.
  IconData get selectedIcon;
}
