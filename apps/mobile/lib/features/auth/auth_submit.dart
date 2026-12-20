import 'package:material_ui/material_ui.dart';

import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/widgets/busy_label.dart';

/// The main button of a form on the sign-in screen.
class AuthSubmit extends StatelessWidget {
  const AuthSubmit({
    super.key,
    required this.label,
    required this.isBusy,
    required this.onPressed,
  });

  final String label;
  final bool isBusy;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => FilledButton(
    onPressed: isBusy ? null : onPressed,
    style: FilledButton.styleFrom(
      minimumSize: const Size.fromHeight(AppSizes.tapTarget),
    ),
    child: BusyLabel(label, isBusy: isBusy),
  );
}
