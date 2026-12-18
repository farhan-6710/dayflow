import 'package:material_ui/material_ui.dart';

import 'package:dayflow/data/app_data.dart';
import 'package:dayflow/features/clients/client_form.dart';
import 'package:dayflow/models/client.dart';
import 'package:dayflow/widgets/form_sheet.dart';
import 'package:dayflow/widgets/save_with_toast.dart';

/// Add, edit and delete for clients, shared by the list and the client page.
abstract final class ClientActions {
  static const _failed = 'Could not save the client';

  /// What deleting a client does, as on web.
  static const deleteMessage =
      'Your private notes about them are deleted and their projects become '
      "personal. They lose portal access. This can't be undone.";

  static Future<void> add(BuildContext context) async {
    final clients = AppDataScope.of(context).clients;
    final client = await showFormSheet<Client>(
      context,
      title: 'New client',
      form: const ClientForm(),
    );
    if (client == null || !context.mounted) return;
    await saveWithToast(
      context,
      () => clients.create(client),
      done: 'Client added',
      failed: _failed,
    );
  }

  static Future<void> edit(BuildContext context, Client client) async {
    final clients = AppDataScope.of(context).clients;
    final edited = await showFormSheet<Client>(
      context,
      title: 'Edit client',
      form: ClientForm(initial: client),
    );
    if (edited == null || !context.mounted) return;
    await saveWithToast(
      context,
      () => clients.save(edited),
      done: 'Client updated',
      failed: _failed,
    );
  }

  /// Call only after the user confirmed. Returns whether they are gone.
  static Future<bool> delete(BuildContext context, Client client) =>
      saveWithToast(
        context,
        () => AppDataScope.of(context).deleteClient(client),
        done: 'Client deleted',
        failed: 'Could not delete the client',
      );
}
