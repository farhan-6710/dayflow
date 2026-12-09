import 'package:material_ui/material_ui.dart';

import 'package:dayflow/data/list_store.dart';
import 'package:dayflow/features/clients/client_extra_fields.dart';
import 'package:dayflow/models/client.dart';
import 'package:dayflow/widgets/active_switch.dart';
import 'package:dayflow/widgets/app_text_field.dart';
import 'package:dayflow/widgets/form_sheet.dart';

/// New or edit client: company, contact and email (required), the optional
/// contact details, and Active. Saves a [Client].
class ClientForm extends StatefulWidget {
  const ClientForm({super.key, this.initial});

  /// The client being edited, or null for a new one.
  final Client? initial;

  @override
  State<ClientForm> createState() => _ClientFormState();
}

class _ClientFormState extends State<ClientForm> {
  static final _email = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  late final _company = TextEditingController(text: widget.initial?.company);
  late final _contact = TextEditingController(text: widget.initial?.contact);
  late final _mail = TextEditingController(text: widget.initial?.email);
  late final _extra = ClientExtraControllers(widget.initial);
  late bool _isActive = widget.initial?.isActive ?? true;

  @override
  void dispose() {
    _company.dispose();
    _contact.dispose();
    _mail.dispose();
    _extra.dispose();
    super.dispose();
  }

  String? _validateEmail(String? value) {
    final email = (value ?? '').trim();
    if (email.isEmpty) return 'Email is required';
    return _email.hasMatch(email)
        ? null
        : 'Enter an email like name@company.com';
  }

  Client _build() => Client(
    id: widget.initial?.id ?? ListStore.newId(),
    company: _company.text.trim(),
    contact: _contact.text.trim(),
    email: _mail.text.trim(),
    mobile: _extra.mobile.text.trim(),
    secondaryContact: _extra.secondaryContact.text.trim(),
    secondaryNumber: _extra.secondaryNumber.text.trim(),
    website: _extra.website.text.trim(),
    isActive: _isActive,
    hasSignedIn: widget.initial?.hasSignedIn ?? false,
  );

  @override
  Widget build(BuildContext context) {
    return SheetForm<Client>(
      onSave: _build,
      fields: [
        AppTextField(
          label: 'Company or brand',
          controller: _company,
          validator: requiredField('Company'),
        ),
        AppTextField(
          label: 'Contact name',
          controller: _contact,
          validator: requiredField('Contact'),
        ),
        AppTextField(
          label: 'Email',
          controller: _mail,
          keyboardType: TextInputType.emailAddress,
          validator: _validateEmail,
        ),
        ClientExtraFields(controllers: _extra),
        ActiveSwitch(
          value: _isActive,
          onChanged: (value) => setState(() => _isActive = value),
        ),
      ],
    );
  }
}
