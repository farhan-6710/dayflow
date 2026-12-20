import 'package:dayflow/data/query.dart';
import 'package:dayflow/models/activity_message.dart';

/// Changes to the loaded chat, from this phone or the live connection. Before
/// the first load there is nothing to change.
extension ChatMessages on Query<List<ActivityMessage>> {
  /// Adds [message], or puts its new version in place of the old one.
  void show(ActivityMessage message) {
    final known = data;
    if (known != null) setData(withMessage(known, message));
  }

  void hide(String id) {
    final known = data;
    if (known != null) setData(withoutMessage(known, id));
  }
}
