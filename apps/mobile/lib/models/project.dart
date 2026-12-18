import 'dart:ui' show Color;

import 'package:dayflow/constants/project_colors.dart';
import 'package:dayflow/models/has_id.dart';

/// A project. [clientId] null means a personal project, like `project_for`.
class Project implements HasId {
  const Project({
    required this.id,
    required this.name,
    required this.clientId,
    required this.colorHex,
    required this.createdAt,
    required this.updatedAt,
    this.isActive = true,
  });

  @override
  final String id;
  final String name;
  final String? clientId;

  /// The stored colour, a key to the shade that shows ([color]).
  final String colorHex;
  final DateTime createdAt;
  final DateTime updatedAt;
  final bool isActive;

  Color get color => ProjectColors.of(colorHex);

  /// The same project with these changes.
  Project copyWith({
    String? name,
    String? Function()? clientId,
    bool? isActive,
  }) => Project(
    id: id,
    name: name ?? this.name,
    clientId: clientId == null ? this.clientId : clientId(),
    colorHex: colorHex,
    createdAt: createdAt,
    updatedAt: updatedAt,
    isActive: isActive ?? this.isActive,
  );
}
