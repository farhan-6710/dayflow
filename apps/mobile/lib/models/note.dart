/// A note's category, with the same values and labels as the web app.
enum NoteCategory {
  general('General'),
  meeting('Meeting'),
  research('Research'),
  decision('Decision'),
  reference('Reference');

  const NoteCategory(this.label);

  final String label;
}

/// A project note. [body] is Markdown.
class Note {
  const Note({
    required this.id,
    required this.projectId,
    required this.title,
    required this.body,
    this.category = NoteCategory.general,
  });

  factory Note.fromJson(Map<String, dynamic> json) => Note(
    id: json['id'] as String,
    projectId: json['project_id'] as String,
    title: json['title'] as String,
    body: json['body'] as String? ?? '',
    category: NoteCategory.values.firstWhere(
      (category) => category.name == json['category'],
      orElse: () => NoteCategory.general,
    ),
  );

  final String id;
  final String projectId;
  final String title;
  final String body;
  final NoteCategory category;

  /// The title, or "Untitled note" when it is empty (as on web).
  String get displayTitle => title.trim().isEmpty ? 'Untitled note' : title;

  /// The same note with new text.
  Note copyWith({String? title, String? body, NoteCategory? category}) => Note(
    id: id,
    projectId: projectId,
    title: title ?? this.title,
    body: body ?? this.body,
    category: category ?? this.category,
  );

  /// The server needs a title, so an empty one is saved as it shows.
  Map<String, dynamic> toJson() => {
    'project_id': projectId,
    'title': displayTitle,
    'body': body,
    'category': category.name,
  };
}
