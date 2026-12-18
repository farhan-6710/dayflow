import 'package:dayflow/models/client_note.dart';

/// Dummy private notes about clients.
abstract final class DummyClientNotes {
  static List<ClientNote> build(DateTime now) {
    DateTime ago(int days, int hours) =>
        now.subtract(Duration(days: days, hours: hours));
    return [
      ClientNote(
        id: 'm1',
        clientId: 'c2',
        body: 'Mukta asked for a gift card page before the holidays.',
        writtenAt: ago(6, 3),
      ),
      ClientNote(
        id: 'm2',
        clientId: 'c2',
        body: 'Shared the first layout. Waiting on photos from the kitchen.',
        writtenAt: ago(3, 1),
      ),
      ClientNote(
        id: 'm3',
        clientId: 'c2',
        body: 'Photos arrived. Going live on the 20th.',
        writtenAt: ago(0, 4),
        isEdited: true,
      ),
      ClientNote(
        id: 'm4',
        clientId: 'c3',
        body: 'They prefer a booking widget that shows room photos.',
        writtenAt: ago(9, 2),
      ),
    ];
  }
}
