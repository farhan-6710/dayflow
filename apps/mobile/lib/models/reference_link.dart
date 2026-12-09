import 'package:dayflow/models/has_id.dart';

/// A doc, ticket or article kept with a project.
class ReferenceLink implements HasId {
  const ReferenceLink({
    required this.id,
    required this.projectId,
    required this.url,
    this.label = '',
  });

  @override
  final String id;
  final String projectId;
  final String url;

  /// Optional name; the URL shows when it is empty.
  final String label;

  String get displayName => label.isEmpty ? url : label;
}
