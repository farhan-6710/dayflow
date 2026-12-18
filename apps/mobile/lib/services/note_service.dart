import 'package:dayflow/models/note.dart';
import 'package:dayflow/services/api_client.dart';
import 'package:dayflow/services/list_service.dart';

/// The project notes (`/notes`), in their saved order.
class NoteService implements ListService<Note> {
  const NoteService(this._api);

  final ApiClient _api;

  static Note fromRow(Json row) => Note(
    id: row['id'] as String,
    projectId: row['project_id'] as String? ?? '',
    title: row['title'] as String,
    body: row['body'] as String? ?? '',
    category: NoteCategory.values.firstWhere(
      (category) => category.name == row['category'],
      orElse: () => NoteCategory.general,
    ),
    updatedAt: DateTime.parse(row['updated_at'] as String).toLocal(),
  );

  /// The server needs a title, so an empty one is saved as it is shown.
  static Json toRow(Note note) => {
    'project_id': note.projectId,
    'title': note.displayTitle,
    'body': note.body,
    'category': note.category.name,
  };

  Future<List<Note>> fetchAll() async =>
      (await _api.rows('/notes')).map(fromRow).toList();

  /// The server puts a new note first.
  @override
  Future<Note> create(Note item) async =>
      fromRow(await _api.row('POST', '/notes', body: toRow(item)));

  @override
  Future<Note> update(Note item) async =>
      fromRow(await _api.row('PUT', '/notes/${item.id}', body: toRow(item)));

  @override
  Future<void> delete(Note item) => _api.row('DELETE', '/notes/${item.id}');

  Future<void> reorder(List<String> ids) =>
      _api.row('PUT', '/notes/order', body: {'ids': ids});
}
