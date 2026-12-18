import 'package:socket_io_client/socket_io_client.dart' as io;

import 'package:dayflow/constants/app_urls.dart';
import 'package:dayflow/models/activity_message.dart';
import 'package:dayflow/models/client_activity.dart';
import 'package:dayflow/services/api_client.dart';

/// The chat of a project (`/activities/messages`), with live updates.
class ChatService {
  const ChatService(this._api);

  final ApiClient _api;

  static const _path = '/activities/messages';

  static ActivityMessage fromRow(Json row) => ActivityMessage(
    id: row['id'] as String,
    projectId: row['project_id'] as String,
    raisedBy: RaisedBy.values.byName(row['raised_by'] as String),
    body: row['body'] as String,
    sentAt: DateTime.parse(row['created_at'] as String).toLocal(),
    isEdited: row['edited_at'] != null,
    workspaceReaction: row['workspace_reaction'] as String?,
    clientReaction: row['client_reaction'] as String?,
  );

  Future<List<ActivityMessage>> fetchFor(String projectId) async =>
      (await _api.rows(
        _path,
        query: {'project_id': projectId},
      )).map(fromRow).toList();

  Future<ActivityMessage> send(
    String projectId,
    RaisedBy side,
    String text,
  ) async {
    final body = {
      'project_id': projectId,
      'raised_by': side.name,
      'body': text,
    };
    return fromRow(await _api.row('POST', _path, body: body));
  }

  Future<ActivityMessage> edit(String id, String text) async =>
      fromRow(await _api.row('PUT', '$_path/$id', body: {'body': text}));

  /// Null takes the reaction back.
  Future<ActivityMessage> react(String id, RaisedBy side, String? emoji) async {
    final body = {'raised_by': side.name, 'reaction': emoji};
    return fromRow(await _api.row('PUT', '$_path/$id/reaction', body: body));
  }

  Future<void> delete(String id) => _api.row('DELETE', '$_path/$id');

  /// Opens the live connection and returns what closes it. [onConnect] also
  /// runs after a lost connection is back, to load what happened in between.
  void Function() listen({
    required void Function() onConnect,
    required void Function(ActivityMessage message) onMessage,
    required void Function(String id) onDeleted,
  }) {
    final socket = io.io(
      AppUrls.api,
      io.OptionBuilder()
          .setTransports(['websocket'])
          .disableAutoConnect()
          .enableForceNew()
          .setAuthFn((send) async => send({'token': await _token()}))
          .build(),
    );
    socket
      ..onConnect((_) => onConnect())
      ..on('activity-message', (row) => onMessage(fromRow(row as Json)))
      ..on(
        'activity-message-deleted',
        (row) => onDeleted((row as Json)['id'] as String),
      )
      ..connect();
    return socket.dispose;
  }

  /// Without a token the server refuses, and the next try asks again.
  Future<String?> _token() async {
    try {
      return await _api.freshToken();
    } on ApiException {
      return null;
    }
  }
}
