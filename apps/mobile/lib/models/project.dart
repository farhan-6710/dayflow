import 'dart:ui' show Color;

import 'package:dayflow/constants/project_colors.dart';

/// A project, personal or for a client.
class Project {
  const Project({
    required this.id,
    required this.name,
    required this.clientId,
    required this.clientName,
    required this.colorHex,
    required this.createdAt,
    required this.updatedAt,
    required this.isActive,
  });

  factory Project.fromJson(Map<String, dynamic> json) => Project(
    id: json['id'] as String,
    name: json['name'] as String,
    clientId: json['project_for'] as String?,
    clientName: json['project_for_label'] as String,
    colorHex: json['color_hex'] as String,
    createdAt: DateTime.parse(json['created_at'] as String).toLocal(),
    updatedAt: DateTime.parse(json['updated_at'] as String).toLocal(),
    isActive: json['is_active'] as bool,
  );

  final String id;
  final String name;

  /// Null for a personal project.
  final String? clientId;

  /// The client's company, or "Myself" for a personal project.
  final String clientName;

  /// The stored colour, a key to the shade that shows ([color]).
  final String colorHex;
  final DateTime createdAt;
  final DateTime updatedAt;
  final bool isActive;

  Color get color => ProjectColors.of(colorHex);
}
