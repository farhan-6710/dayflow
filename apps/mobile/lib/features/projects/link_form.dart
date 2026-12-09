import 'package:material_ui/material_ui.dart';

import 'package:dayflow/data/list_store.dart';
import 'package:dayflow/models/reference_link.dart';
import 'package:dayflow/utils/safe_link.dart';
import 'package:dayflow/widgets/app_text_field.dart';
import 'package:dayflow/widgets/form_sheet.dart';

/// New or edit reference link: web address and an optional name.
class LinkForm extends StatefulWidget {
  const LinkForm({super.key, required this.projectId, this.initial});

  final String projectId;

  /// The link being edited, or null for a new one.
  final ReferenceLink? initial;

  @override
  State<LinkForm> createState() => _LinkFormState();
}

class _LinkFormState extends State<LinkForm> {
  late final _url = TextEditingController(text: widget.initial?.url);
  late final _label = TextEditingController(text: widget.initial?.label);

  @override
  void dispose() {
    _url.dispose();
    _label.dispose();
    super.dispose();
  }

  ReferenceLink _build() => ReferenceLink(
    id: widget.initial?.id ?? ListStore.newId(),
    projectId: widget.projectId,
    url: _url.text.trim(),
    label: _label.text.trim(),
  );

  @override
  Widget build(BuildContext context) {
    return SheetForm<ReferenceLink>(
      onSave: _build,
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
