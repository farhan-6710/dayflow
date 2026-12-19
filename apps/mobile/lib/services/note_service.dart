import 'package:dayflow/models/note.dart';
import 'package:dayflow/services/api_client.dart';

/// Get the notes of a project, in their saved order.
Future<List<Note>> getNotes(String projectId) async {
  final rows = await api.getList('/notes', query: {'project_id': projectId});
  return rows.map(Note.fromJson).toList();
}

/// Add a note, at the top of the list.
Future<Note> createNote(Note note) async =>
    Note.fromJson(await api.post('/notes', note.toJson()));

/// Change a note.
Future<Note> updateNote(Note note) async =>
    Note.fromJson(await api.put('/notes/${note.id}', note.toJson()));

/// Save the order after dragging. [ids] is every id, first to last.
Future<void> reorderNotes(List<String> ids) =>
    api.put('/notes/order', {'ids': ids});

/// Delete a note.
Future<void> deleteNote(String id) => api.delete('/notes/$id');
