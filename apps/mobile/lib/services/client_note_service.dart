import 'package:dayflow/models/client_note.dart';
import 'package:dayflow/services/api_client.dart';
import 'package:dayflow/services/list_service.dart';

/// The private notes on a client's page (`/client-messages`). Only the
/// freelancer sees them.
class ClientNoteService implements ListService<ClientNote> {
  const ClientNoteService(this._api);

  final ApiClient _api;

  static ClientNote fromRow(Json row) => ClientNote(
    id: row['id'] as String,
    clientId: row['client_id'] as String,
    body: row['body'] as String,
    writtenAt: DateTime.parse(row['created_at'] as String).toLocal(),
    isEdited: row['updated_at'] != row['created_at'],
  );

  Future<List<ClientNote>> fetchFor(String clientId) async => (await _api.rows(
    '/client-messages',
    query: {'client_id': clientId},
  )).map(fromRow).toList();

  @override
  Future<ClientNote> create(ClientNote item) async {
    final body = {'client_id': item.clientId, 'body': item.body};
    return fromRow(await _api.row('POST', '/client-messages', body: body));
  }

  @override
  Future<ClientNote> update(ClientNote item) async {
    final path = '/client-messages/${item.id}';
    return fromRow(await _api.row('PUT', path, body: {'body': item.body}));
  }

  @override
  Future<void> delete(ClientNote item) =>
      _api.row('DELETE', '/client-messages/${item.id}');
}
