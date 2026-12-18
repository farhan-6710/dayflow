import 'dart:ui' show Color;

import 'package:dayflow/constants/project_colors.dart';

/// A project a freelancer shares with the signed-in client.
class PortalProject {
  const PortalProject({
    required this.id,
    required this.name,
    required this.colorHex,
    required this.freelancer,
  });

  final String id;
  final String name;
  final String colorHex;

  /// The freelancer's name.
  final String freelancer;

  Color get color => ProjectColors.of(colorHex);
}
