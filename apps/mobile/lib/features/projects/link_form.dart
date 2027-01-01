import 'package:dayflow/models/reference_link.dart';
import 'package:dayflow/services/link_service.dart';
import 'package:dayflow/utils/safe_link.dart';
import 'package:dayflow/widgets/forms/app_text_field.dart';
import 'package:dayflow/widgets/forms/sheet_form.dart';
import 'package:material_ui/material_ui.dart';

/// Adds a link to a project, or edits [link]: address and an optional name.
class LinkForm extends StatefulWidget {
  const LinkForm({
    super.key,
    required this.projectId,
    this.link,
    required this.onSaved,
  });

  final String projectId;
  final ReferenceLink? link;

  /// Loads the project's links again.
  final Future<void> Function() onSaved;

  @override
  State<LinkForm> createState() => _LinkFormState();
}

class _LinkFormState extends State<LinkForm> {
  late final _url = TextEditingController(text: widget.link?.url);
  late final _label = TextEditingController(text: widget.link?.label);

  @override
  void dispose() {
    _url.dispose();
    _label.dispose();
    super.dispose();
  }

  Future<String> _save() async {
    final isNew = widget.link == null;
    final link = ReferenceLink(
      id: widget.link?.id ?? '',
      projectId: widget.projectId,
      url: _url.text.trim(),
      label: _label.text.trim(),
    );
    if (isNew) {
      await createLink(link);
    } else {
      await updateLink(link);
    }
    await widget.onSaved();
    return isNew ? 'Link added' : 'Link updated';
  }

  @override
  Widget build(BuildContext context) {
    return SheetForm(
      itemName: 'link',
      isNew: widget.link == null,
      onSave: _save,
      fields: [
        AppTextField(
          label: 'Web address',
          hint: 'https://',
          controller: _url,
          keyboardType: TextInputType.url,
          validator: SafeLink.validate,
        ),
        AppTextField(
          label: 'Name (optional)',
          hint: 'e.g. Proposal PDF',
          controller: _label,
        ),
      ],
    );
  }
}
