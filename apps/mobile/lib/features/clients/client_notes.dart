import 'package:material_ui/material_ui.dart';

import 'package:dayflow/data/app_data.dart';
import 'package:dayflow/features/clients/client_note_row.dart';
import 'package:dayflow/models/client_note.dart';
import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/widgets/app_card.dart';
import 'package:dayflow/widgets/app_empty_state.dart';
import 'package:dayflow/widgets/app_section_header.dart';
import 'package:dayflow/widgets/message_composer.dart';
import 'package:dayflow/widgets/save_with_toast.dart';

/// The freelancer's private notes about a client, oldest first: write, edit
/// and delete. The client never sees them.
class ClientNotes extends StatefulWidget {
  const ClientNotes({
    super.key,
    required this.clientId,
    required this.clientName,
    required this.notes,
  });

  final String clientId;
  final String clientName;
  final List<ClientNote> notes;

  @override
  State<ClientNotes> createState() => _ClientNotesState();
}

class _ClientNotesState extends State<ClientNotes> {
  /// The note being edited, or null when writing a new one.
  ClientNote? _editing;

  Future<bool> _save(String text) async {
    final store = AppDataScope.of(context).clientNotes;
    final editing = _editing;
    final note = ClientNote(
      id: editing?.id ?? '',
      clientId: widget.clientId,
      body: text,
      writtenAt: editing?.writtenAt ?? DateTime.now(),
    );
    final saved = await saveWithToast(
      context,
      () => editing == null ? store.create(note) : store.save(note),
      done: editing == null ? 'Note saved' : 'Note updated',
      failed: 'Could not save the note',
    );
    if (saved && mounted) setState(() => _editing = null);
    return saved;
  }

  Future<void> _delete(ClientNote note) async {
    final deleted = await saveWithToast(
      context,
      () => AppDataScope.of(context).clientNotes.delete(note),
      done: 'Note deleted',
      failed: 'Could not delete the note',
    );
    final wasEdited = _editing?.id == note.id;
    if (deleted && wasEdited && mounted) setState(() => _editing = null);
  }

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(AppSpace.lg),
      child: Column(
        spacing: AppSpace.sm,
        children: [
          const AppSectionHeader(title: 'Private notes'),
          if (widget.notes.isEmpty)
            AppEmptyState(
              icon: Icons.sticky_note_2_outlined,
              title: 'No notes yet',
              message:
                  'Keep updates about ${widget.clientName} here. Only you can '
                  'see them.',
            ),
          for (final note in widget.notes)
            ClientNoteRow(
              key: ValueKey(note.id),
              note: note,
              onEdit: () => setState(() => _editing = note),
              onDelete: () => _delete(note),
            ),
          MessageComposer(
            // A new key refills the field when editing starts or ends.
            key: ValueKey(_editing?.id),
            initialText: _editing?.body ?? '',
            isEditing: _editing != null,
            hint: 'Write a private note',
            onSend: _save,
            onCancel: () => setState(() => _editing = null),
          ),
        ],
      ),
    );
  }
}
