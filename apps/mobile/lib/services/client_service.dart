import 'package:dayflow/models/client.dart';
import 'package:dayflow/services/api_client.dart';

/// Get all clients, for the choice in the project and task forms.
Future<List<Client>> getClients() async =>
    (await api.getList('/clients')).map(Client.fromJson).toList();
