import 'dart:ui' show Color;

import 'package:dayflow/models/has_id.dart';

/// A project. [clientId] null means a personal project, like `project_for`.
class Project implements HasId {
  const Project({
    required this.id,
    required this.name,
    required this.clientId,
    required this.color,
    required this.createdAt,
    required this.updatedAt,
    this.isActive = true,
  });

  @override
  final String id;
  final String name;
  final String? clientId;

  /// A project's own colour, like `color_hex` in the database.
  final Color color;
  final DateTime createdAt;
  final DateTime updatedAt;
  final bool isActive;

  /// The same project, marked as changed now.
  Project copyWith({
    String? name,
    String? Function()? clientId,
    bool? isActive,
  }) => Project(
    id: id,
    name: name ?? this.name,
    clientId: clientId == null ? this.clientId : clientId(),
    color: color,
    createdAt: createdAt,
    updatedAt: DateTime.now(),
    isActive: isActive ?? this.isActive,
  );
}
