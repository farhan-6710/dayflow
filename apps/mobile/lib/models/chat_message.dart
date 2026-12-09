import 'package:dayflow/models/has_id.dart';

/// One message in a client's Conversation.
class ChatMessage implements HasId {
  const ChatMessage({
    required this.id,
    required this.clientId,
    required this.body,
    required this.sentAt,
    this.edited = false,
  });

  @override
  final String id;
  final String clientId;
  final String body;
  final DateTime sentAt;
  final bool edited;
}
