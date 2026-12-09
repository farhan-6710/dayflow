import 'package:dayflow/models/has_id.dart';

/// A dashboard todo: one `todos` row. [done] is `status = 'completed'`,
/// [details] is `description`.
class Todo implements HasId {
  const Todo({
    required this.id,
    required this.title,
    required this.details,
    this.done = false,
  });

  @override
  final String id;
  final String title;
  final String details;
  final bool done;

  Todo copyWith({String? title, String? details, bool? done}) => Todo(
    id: id,
    title: title ?? this.title,
    details: details ?? this.details,
    done: done ?? this.done,
  );
}
