import 'package:flutter/widgets.dart' show IconData;

import 'package:dayflow/models/portal.dart';

/// One row on the More screen. It opens [route], or switches to [portal].
class MenuItem {
  const MenuItem({
    required this.icon,
    required this.title,
    this.subtitle,
    this.route,
    this.portal,
  });

  final IconData icon;
  final String title;
  final String? subtitle;

  /// A name from `AppRoutes`.
  final String? route;
  final Portal? portal;
}
