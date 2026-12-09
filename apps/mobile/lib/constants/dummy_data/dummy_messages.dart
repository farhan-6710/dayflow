import 'package:dayflow/models/chat_message.dart';

/// Dummy Conversation messages with clients.
abstract final class DummyMessages {
  static List<ChatMessage> build(DateTime now) {
    DateTime ago(int days, int hours) =>
        now.subtract(Duration(days: days, hours: hours));
    return [
      ChatMessage(
        id: 'm1',
        clientId: 'c2',
        body: 'Mukta asked for a gift card page before the holidays.',
        sentAt: ago(6, 3),
      ),
      ChatMessage(
        id: 'm2',
        clientId: 'c2',
        body: 'Shared the first layout. Waiting on photos from the kitchen.',
        sentAt: ago(3, 1),
      ),
      ChatMessage(
        id: 'm3',
        clientId: 'c2',
        body: 'Photos arrived. Going live on the 20th.',
        sentAt: ago(0, 4),
        edited: true,
      ),
      ChatMessage(
        id: 'm4',
        clientId: 'c3',
        body: 'They prefer a booking widget that shows room photos.',
        sentAt: ago(9, 2),
      ),
    ];
  }
}
