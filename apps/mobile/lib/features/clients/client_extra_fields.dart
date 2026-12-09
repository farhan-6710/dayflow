import 'package:material_ui/material_ui.dart';

import 'package:dayflow/models/client.dart';
import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/utils/safe_link.dart';
import 'package:dayflow/widgets/app_text_field.dart';

/// The text of the optional client details, owned by the client form.
class ClientExtraControllers {
  ClientExtraControllers(Client? client)
    : mobile = TextEditingController(text: client?.mobile),
      secondaryContact = TextEditingController(text: client?.secondaryContact),
      secondaryNumber = TextEditingController(text: client?.secondaryNumber),
      website = TextEditingController(text: client?.website);

  final TextEditingController mobile;
  final TextEditingController secondaryContact;
  final TextEditingController secondaryNumber;
  final TextEditingController website;

  void dispose() {
    for (final controller in [
      mobile,
      secondaryContact,
      secondaryNumber,
      website,
    ]) {
      controller.dispose();
    }
  }
}

/// Mobile, secondary contact and number, and website. All optional; a
/// website, when given, must be a safe http or https link.
class ClientExtraFields extends StatelessWidget {
  const ClientExtraFields({super.key, required this.controllers});

  final ClientExtraControllers controllers;

  @override
  Widget build(BuildContext context) {
    return Column(
      spacing: AppSpace.lg,
      children: [
        AppTextField(
          label: 'Mobile (optional)',
          controller: controllers.mobile,
          keyboardType: TextInputType.phone,
        ),
        AppTextField(
          label: 'Secondary contact (optional)',
          controller: controllers.secondaryContact,
        ),
        AppTextField(
          label: 'Secondary number (optional)',
          controller: controllers.secondaryNumber,
          keyboardType: TextInputType.phone,
        ),
        AppTextField(
          label: 'Website (optional)',
          hint: 'https://',
          controller: controllers.website,
          keyboardType: TextInputType.url,
          validator: (value) =>
              (value ?? '').trim().isEmpty ? null : SafeLink.validate(value),
        ),
      ],
    );
  }
}
