import 'package:dayflow/data/app_data.dart';
import 'package:dayflow/models/client.dart';
import 'package:dayflow/models/project.dart';

/// What ties the lists together: names, and deletes that reach other lists.
/// The server deletes the linked rows; here the app's lists follow.
extension AppDataRelations on AppData {
  /// A client project's company name, or "Personal" (as on web).
  String clientName(String? clientId) {
    if (clientId == null) return 'Personal';
    return clients.byId(clientId)?.company ?? 'Unknown client';
  }

  /// A project's links, notes and activities go with it.
  Future<void> deleteProject(Project project) async {
    await projects.delete(project);
    links.removeWhere((link) => link.projectId == project.id);
    notes.removeWhere((note) => note.projectId == project.id);
    activities.removeWhere((activity) => activity.projectId == project.id);
    await countOpenActivities();
  }

  /// The private notes about a client go too; their projects become personal.
  Future<void> deleteClient(Client client) async {
    await clients.delete(client);
    clientNotes.removeWhere((note) => note.clientId == client.id);
    for (final project in projects.value) {
      if (project.clientId != client.id) continue;
      projects.update(project.copyWith(clientId: () => null));
    }
  }
}
