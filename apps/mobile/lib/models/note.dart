import 'package:dayflow/models/has_id.dart';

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

/// A project note. [body] is Markdown, as stored in `notes.body`.
class Note implements HasId {
  const Note({
    required this.id,
    required this.projectId,
    required this.title,
    required this.body,
    required this.updatedAt,
    this.category = NoteCategory.general,
  });

  @override
  final String id;
  final String projectId;
  final String title;
  final String body;
  final NoteCategory category;
  final DateTime updatedAt;

  /// The title, or "Untitled note" when it is empty (as on web).
  String get displayTitle => title.trim().isEmpty ? 'Untitled note' : title;

  /// The same note with new text, marked as changed now.
  Note copyWith({
    String? id,
    String? title,
    String? body,
    NoteCategory? category,
  }) => Note(
    id: id ?? this.id,
    projectId: projectId,
    title: title ?? this.title,
    body: body ?? this.body,
    category: category ?? this.category,
    updatedAt: DateTime.now(),
  );
}
