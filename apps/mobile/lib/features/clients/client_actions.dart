import 'package:material_ui/material_ui.dart';

import 'package:dayflow/data/app_data.dart';
import 'package:dayflow/features/clients/client_form.dart';
import 'package:dayflow/models/client.dart';
import 'package:dayflow/widgets/app_toast.dart';
import 'package:dayflow/widgets/form_sheet.dart';

/// Add, edit and delete for clients, shared by the list and the client page.
abstract final class ClientActions {
  /// What deleting a client does, as on web.
  static const deleteMessage =
      'Their conversation is deleted and their projects become personal. '
      "They lose portal access. This can't be undone.";

  static Future<void> add(BuildContext context) async {
    final store = AppDataScope.of(context).clients;
    final client = await showFormSheet<Client>(
      context,
      title: 'New client',
      form: const ClientForm(),
    );
    if (client == null || !context.mounted) return;
    store.add(client);
    showAppToast(context, 'Client added');
  }

  static Future<void> edit(BuildContext context, Client client) async {
    final store = AppDataScope.of(context).clients;
    final edited = await showFormSheet<Client>(
      context,
      title: 'Edit client',
      form: ClientForm(initial: client),
    );
    if (edited == null || !context.mounted) return;
    store.update(edited);
    showAppToast(context, 'Client updated');
  }

  /// Call only after the user confirmed.
  static void delete(BuildContext context, Client client) {
    AppDataScope.of(context).deleteClient(client.id);
    showAppToast(context, 'Client deleted');
  }
}
