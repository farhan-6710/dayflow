/// A todo on Home.
class Todo {
  const Todo({
    required this.id,
    required this.title,
    required this.details,
    this.isDone = false,
  });

  factory Todo.fromJson(Map<String, dynamic> json) => Todo(
    id: json['id'] as String,
    title: json['title'] as String,
    details: json['description'] as String? ?? '',
    isDone: json['status'] == 'completed',
  );

  final String id;
  final String title;
  final String details;
  final bool isDone;

  /// The text only. The tick has its own request.
  Map<String, dynamic> toJson() => {
    'title': title,
    'description': details.isEmpty ? null : details,
  };
}
