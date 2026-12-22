import 'package:dayflow/data/query.dart';
import 'package:dayflow/models/activity_message.dart';

/// Changes to the loaded chat, from this phone or the live connection. Before
/// the first load there is nothing to change.
extension ChatMessages on Query<List<ActivityMessage>> {
  /// Adds [message], or puts its new version in place of the old one. One can
  /// arrive twice: as the answer to a save and over the live connection.
  void show(ActivityMessage message) {
    final known = data;
    if (known == null) return;
    final isNew = known.every((item) => item.id != message.id);
    setData([
      for (final item in known) item.id == message.id ? message : item,
      if (isNew) message,
    ]);
  }

  void hide(String id) {
    final known = data;
    if (known == null) return;
    setData(known.where((message) => message.id != id).toList());
  }
}
