import 'dart:async';

import 'package:dayflow/constants/app_urls.dart';
import 'package:dayflow/models/activity_message.dart';
import 'package:dayflow/models/app_portal.dart';
import 'package:dayflow/services/api_answer.dart';
import 'package:dayflow/services/api_client.dart';
import 'package:socket_io_client/socket_io_client.dart' as io;

const _path = '/activities/messages';

/// Get the chat of a project, oldest message first.
Future<List<ActivityMessage>> getMessages(String projectId) async {
  final rows = await api.getList(_path, query: {'project_id': projectId});
  return rows.map(ActivityMessage.fromJson).toList();
}

/// Write a message.
Future<ActivityMessage> createMessage(
  AppPortal side,
  String projectId,
  String text,
) async {
  final body = {'project_id': projectId, 'raised_by': side.name, 'body': text};
  return ActivityMessage.fromJson(await api.post(_path, body));
}

/// Change the text of an own message.
Future<ActivityMessage> updateMessage(String id, String text) async =>
    ActivityMessage.fromJson(await api.put('$_path/$id', {'body': text}));

/// React to a message. Null takes the reaction back.
Future<ActivityMessage> reactToMessage(
  AppPortal side,
  String id,
  String? emoji,
) async {
  final body = {'raised_by': side.name, 'reaction': emoji};
  return ActivityMessage.fromJson(await api.put('$_path/$id/reaction', body));
}

/// Delete an own message.
Future<void> deleteMessage(String id) => api.delete('$_path/$id');

/// Opens the live connection and returns the function that closes it.
typedef ChatConnector = void Function() Function({
  required void Function() onConnect,
  required void Function(ActivityMessage message) onMessage,
  required void Function(String id) onDeleted,
});

/// New, changed and deleted messages of every project arrive the moment they
/// are saved. [onConnect] also runs when a lost connection is back.
void Function() connectToChat({
  required void Function() onConnect,
  required void Function(ActivityMessage message) onMessage,
  required void Function(String id) onDeleted,
}) {
  final options = io.OptionBuilder()
      .setTransports(['websocket'])
      .disableAutoConnect()
      .enableForceNew()
      .setAuthFn((send) async => send({'token': await _tokenOrNull()}))
      .build();
  final socket = io.io(AppUrls.api, options);
  Timer? retry;

  socket.onConnect((_) => onConnect());
  socket.on(
    'activity-message',
    (row) => onMessage(ActivityMessage.fromJson(row as Json)),
  );
  socket.on(
    'activity-message-deleted',
    (row) => onDeleted((row as Json)['id'] as String),
  );
  // Socket.IO tries a lost connection again itself, but not one the server refused
  socket.onConnectError((_) {
    if (socket.active) return;
    retry?.cancel();
    retry = Timer(const Duration(seconds: 5), socket.connect);
  });
  socket.connect();

  return () {
    retry?.cancel();
    socket.dispose();
  };
}

/// Without a token the server refuses, and the next try asks again.
Future<String?> _tokenOrNull() async {
  try {
    return await api.freshToken();
  } on ApiException {
    return null;
  }
}
