import 'package:dayflow/models/client_activity.dart';
import 'package:dayflow/models/has_id.dart';

/// One message in a project's chat between the freelancer and the client.
class ActivityMessage implements HasId {
  const ActivityMessage({
    required this.id,
    required this.projectId,
    required this.raisedBy,
    required this.body,
    required this.sentAt,
    this.isEdited = false,
    this.workspaceReaction,
    this.clientReaction,
  });

  @override
  final String id;
  final String projectId;

  /// The side that wrote it.
  final RaisedBy raisedBy;
  final String body;
  final DateTime sentAt;
  final bool isEdited;

  /// Each side can leave one emoji.
  final String? workspaceReaction;
  final String? clientReaction;

  /// The reactions a message can get. The server accepts only these.
  static const reactionChoices = ['👍', '❤️', '😂', '🎉', '👀', '🙏'];

  List<String> get reactions => [?workspaceReaction, ?clientReaction];

  String? reactionOf(RaisedBy side) =>
      side == RaisedBy.client ? clientReaction : workspaceReaction;
}
