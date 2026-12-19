/// One message in the chat of a project, between the freelancer and the client.
class ActivityMessage {
  const ActivityMessage({
    required this.id,
    required this.projectId,
    required this.isMine,
    required this.body,
    required this.sentAt,
    required this.isEdited,
    required this.myReaction,
    required this.clientReaction,
  });

  factory ActivityMessage.fromJson(Map<String, dynamic> json) =>
      ActivityMessage(
        id: json['id'] as String,
        projectId: json['project_id'] as String,
        isMine: json['raised_by'] == 'workspace',
        body: json['body'] as String,
        sentAt: DateTime.parse(json['created_at'] as String).toLocal(),
        isEdited: json['edited_at'] != null,
        myReaction: json['workspace_reaction'] as String?,
        clientReaction: json['client_reaction'] as String?,
      );

  final String id;
  final String projectId;

  /// Written by the freelancer, who uses this app. The client wrote the others.
  final bool isMine;
  final String body;
  final DateTime sentAt;
  final bool isEdited;

  /// Each side can leave one emoji.
  final String? myReaction;
  final String? clientReaction;

  /// The reactions a message can get. The server accepts only these.
  static const reactionChoices = ['👍', '❤️', '😂', '🎉', '👀', '🙏'];

  List<String> get reactions => [?myReaction, ?clientReaction];
}

/// [messages] with [message] added, or in place of its older version. One can
/// arrive twice: as the answer to a save and over the live connection.
List<ActivityMessage> withMessage(
  List<ActivityMessage> messages,
  ActivityMessage message,
) => [
  for (final item in messages) item.id == message.id ? message : item,
  if (messages.every((item) => item.id != message.id)) message,
];
