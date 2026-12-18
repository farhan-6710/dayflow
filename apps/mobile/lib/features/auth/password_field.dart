import 'package:material_ui/material_ui.dart';

import 'package:dayflow/theme/app_palette.dart';
import 'package:dayflow/widgets/app_text_field.dart';
import 'package:dayflow/widgets/form_sheet.dart';

/// The password of the sign-in form, with a show/hide toggle.
class PasswordField extends StatefulWidget {
  const PasswordField({super.key, required this.controller});

  final TextEditingController controller;

  @override
  State<PasswordField> createState() => _PasswordFieldState();
}

class _PasswordFieldState extends State<PasswordField> {
  bool _hidden = true;

  @override
  Widget build(BuildContext context) {
    return AppTextField(
      label: 'Password',
      controller: widget.controller,
      validator: requiredField('Password'),
      obscure: _hidden,
      suffix: IconButton(
        tooltip: _hidden ? 'Show password' : 'Hide password',
        onPressed: () => setState(() => _hidden = !_hidden),
        icon: Icon(
          _hidden ? Icons.visibility_outlined : Icons.visibility_off_outlined,
          color: context.palette.mutedForeground,
        ),
      ),
    );
  }
}
