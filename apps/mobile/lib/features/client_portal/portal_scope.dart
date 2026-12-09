import 'package:dayflow/constants/demo_client.dart';
import 'package:dayflow/data/app_data.dart';
import 'package:dayflow/models/client_activity.dart';
import 'package:dayflow/models/project.dart';

/// What the portal's client can see, like `fetch_client_portal_projects()`:
/// only their own projects and those projects' activities.
abstract final class PortalScope {
  static const clientId = DemoClient.id;

  static List<Project> projects(AppData data) => data.projects.value
      .where((project) => project.clientId == clientId)
      .toList();

  static List<ClientActivity> activities(AppData data) {
    final ids = {for (final project in projects(data)) project.id};
    return data.activities.value
        .where((activity) => ids.contains(activity.projectId))
        .toList();
  }

  /// Completed and total activities of one kind, for "3/5" style cards.
  static ({int done, int total}) progress(
    List<ClientActivity> activities,
    ActivityKind kind,
  ) {
    final ofKind = activities.where((activity) => activity.kind == kind);
    final done = ofKind.where((a) => a.status == ActivityStatus.completed);
    return (done: done.length, total: ofKind.length);
  }
}
