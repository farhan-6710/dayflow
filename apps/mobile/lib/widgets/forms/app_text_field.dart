import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/theme/app_palette.dart';
import 'package:dayflow/theme/app_text_styles.dart';
import 'package:material_ui/material_ui.dart';

/// A label above an input. Borders and fill come from the theme.
/// With [onTap] and [readOnly] it acts as a picker field (date or time).
class AppTextField extends StatelessWidget {
  const AppTextField({
    super.key,
    required this.label,
    this.controller,
    this.validator,
    this.hint,
    this.obscure = false,
    this.readOnly = false,
    this.isEnabled = true,
    this.onTap,
    this.suffix,
    this.keyboardType,
    this.autofillHints,
    this.onSubmitted,
  });

  final String label;
  final TextEditingController? controller;
  final FormFieldValidator<String>? validator;
  final String? hint;
  final bool obscure;
  final bool readOnly;
  final bool isEnabled;
  final VoidCallback? onTap;
  final Widget? suffix;
  final TextInputType? keyboardType;

  /// What the phone may fill in, such as a saved password.
  final List<String>? autofillHints;

  /// The done key of the keyboard.
  final VoidCallback? onSubmitted;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 6,
      children: [
        Text(
          label,
          style: AppTextStyles.label.copyWith(color: palette.foreground),
        ),
        TextFormField(
          controller: controller,
          validator: validator,
          obscureText: obscure,
          readOnly: readOnly,
          enabled: isEnabled,
          onTap: onTap,
          keyboardType: keyboardType,
          autofillHints: autofillHints,
          onFieldSubmitted: (_) => onSubmitted?.call(),
          style: AppTextStyles.body.copyWith(
            color: isEnabled ? palette.foreground : palette.mutedForeground,
          ),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: AppTextStyles.body.copyWith(
              color: palette.mutedForeground,
            ),
            suffixIcon: suffix,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: AppSpace.md,
              vertical: 12,
            ),
          ),
        ),
      ],
    );
  }
}
