import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/widgets/loading_button_label.dart';
import 'package:material_ui/material_ui.dart';

/// The main button of a form on the sign-in screen.
class AuthSubmitButton extends StatelessWidget {
  const AuthSubmitButton({
    super.key,
    required this.label,
    required this.isLoading,
    required this.onPressed,
  });

  final String label;
  final bool isLoading;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => FilledButton(
    onPressed: isLoading ? null : onPressed,
    style: FilledButton.styleFrom(
      minimumSize: const Size.fromHeight(AppSizes.tapTarget),
    ),
    child: LoadingButtonLabel(label, isLoading: isLoading),
  );
}
