import 'package:dayflow/models/portal_project.dart';
import 'package:dayflow/services/api_client.dart';

/// What freelancers share with the signed-in user as their client (`/portal`).
class PortalService {
  const PortalService(this._api);

  final ApiClient _api;

  static PortalProject fromRow(Json row) => PortalProject(
    id: row['id'] as String,
    name: row['name'] as String,
    colorHex: row['color_hex'] as String,
    freelancer: row['provider_name'] as String,
  );

  /// Connects the user to every client record with their email, the first
  /// time. True when they are someone's client.
  Future<bool> link() async =>
      (await _api.row('POST', '/portal/link'))['is_client'] as bool;

  Future<List<PortalProject>> fetchProjects() async =>
      (await _api.rows('/portal/projects')).map(fromRow).toList();
}
