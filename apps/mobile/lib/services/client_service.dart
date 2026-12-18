import 'package:dayflow/models/client.dart';
import 'package:dayflow/services/api_client.dart';
import 'package:dayflow/services/list_service.dart';

/// The workspace's clients (`/clients`).
class ClientService implements ListService<Client> {
  const ClientService(this._api);

  final ApiClient _api;

  static Client fromRow(Json row) => Client(
    id: row['id'] as String,
    company: row['company_name'] as String,
    contact: row['client_name'] as String? ?? '',
    email: row['email'] as String? ?? '',
    mobile: row['mobile_number'] as String? ?? '',
    secondaryContact: row['secondary_contact_name'] as String? ?? '',
    secondaryNumber: row['secondary_contact_number'] as String? ?? '',
    website: row['website_url'] as String? ?? '',
    isActive: row['is_active'] as bool,
    hasPortalAccess: row['portal_enabled'] as bool,
    hasSignedIn: row['auth_user_id'] != null,
  );

  static Json toRow(Client client) {
    String? orNull(String text) => text.isEmpty ? null : text;
    return {
      'company_name': client.company,
      'client_name': orNull(client.contact),
      'email': orNull(client.email),
      'mobile_number': orNull(client.mobile),
      'secondary_contact_name': orNull(client.secondaryContact),
      'secondary_contact_number': orNull(client.secondaryNumber),
      'website_url': orNull(client.website),
      'is_active': client.isActive,
    };
  }

  Future<List<Client>> fetchAll() async =>
      (await _api.rows('/clients')).map(fromRow).toList();

  /// The server makes every new client active, so an inactive one is saved
  /// once more.
  @override
  Future<Client> create(Client item) async {
    final row = await _api.row('POST', '/clients', body: toRow(item));
    return item.isActive ? fromRow(row) : _save(row['id'] as String, item);
  }

  @override
  Future<Client> update(Client item) => _save(item.id, item);

  Future<Client> _save(String id, Client client) async =>
      fromRow(await _api.row('PUT', '/clients/$id', body: toRow(client)));

  @override
  Future<void> delete(Client item) => _api.row('DELETE', '/clients/${item.id}');
}
