/// A doc, ticket or article kept with a project.
class ReferenceLink {
  const ReferenceLink({
    required this.id,
    required this.projectId,
    required this.url,
    this.label = '',
  });

  factory ReferenceLink.fromJson(Map<String, dynamic> json) => ReferenceLink(
    id: json['id'] as String,
    projectId: json['project_id'] as String,
    url: json['url'] as String,
    label: json['label'] as String? ?? '',
  );

  final String id;
  final String projectId;
  final String url;

  /// Optional name. The address shows when it is empty.
  final String label;

  String get displayName => label.isEmpty ? url : label;

  Map<String, dynamic> toJson() => {
    'project_id': projectId,
    'url': url,
    'label': label.isEmpty ? null : label,
  };
}
