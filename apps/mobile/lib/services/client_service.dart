import 'package:dayflow/models/client.dart';
import 'package:dayflow/services/api_client.dart';

/// Get all clients, for the choice in the project and task forms.
Future<List<Client>> getClients() async {
  final rows = await api.getList('/clients');
  return rows.map(Client.fromJson).toList();
}
