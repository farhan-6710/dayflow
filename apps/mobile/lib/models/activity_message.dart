import 'package:dayflow/models/activity_side.dart';

export 'package:dayflow/models/activity_side.dart';

/// One message in the chat of a project, between the freelancer and the client.
class ActivityMessage {
  const ActivityMessage({
    required this.id,
    required this.projectId,
    required this.isFromClient,
    required this.body,
    required this.sentAt,
    required this.isEdited,
    required this.workspaceReaction,
    required this.clientReaction,
  });

  factory ActivityMessage.fromJson(Map<String, dynamic> json) =>
      ActivityMessage(
        id: json['id'] as String,
        projectId: json['project_id'] as String,
        isFromClient: json['raised_by'] == 'client',
        body: json['body'] as String,
        sentAt: DateTime.parse(json['created_at'] as String).toLocal(),
        isEdited: json['edited_at'] != null,
        workspaceReaction: json['workspace_reaction'] as String?,
        clientReaction: json['client_reaction'] as String?,
      );

  final String id;
  final String projectId;

  /// The freelancer wrote the others.
  final bool isFromClient;
  final String body;
  final DateTime sentAt;
  final bool isEdited;

  /// Each side can leave one emoji.
  final String? workspaceReaction;
  final String? clientReaction;

  /// The reactions a message can get. The server accepts only these.
  static const reactionChoices = ['👍', '❤️', '😂', '🎉', '👀', '🙏'];

  List<String> get reactions => [?workspaceReaction, ?clientReaction];

  bool isMine(ActivitySide side) => isFromClient == side.isClient;

  String? myReaction(ActivitySide side) =>
      side.isClient ? clientReaction : workspaceReaction;
}

/// [messages] with [message] added, or in place of its older version. One can
/// arrive twice: as the answer to a save and over the live connection.
/// [messages] without the one with [id].
List<ActivityMessage> withoutMessage(
  List<ActivityMessage> messages,
  String id,
) => [
  for (final message in messages)
    if (message.id != id) message,
];

List<ActivityMessage> withMessage(
  List<ActivityMessage> messages,
  ActivityMessage message,
) => [
  for (final item in messages) item.id == message.id ? message : item,
  if (messages.every((item) => item.id != message.id)) message,
];
