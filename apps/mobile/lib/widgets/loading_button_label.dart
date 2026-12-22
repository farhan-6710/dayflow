import 'package:material_ui/material_ui.dart';

/// The label of a button, or a spinner while its save is running.
class LoadingButtonLabel extends StatelessWidget {
  const LoadingButtonLabel(this.text, {super.key, required this.isLoading});

  final String text;
  final bool isLoading;

  @override
  Widget build(BuildContext context) => isLoading
      ? SizedBox.square(
          dimension: 20,
          child: CircularProgressIndicator(
            strokeWidth: 2,
            semanticsLabel: text,
          ),
        )
      : Text(text);
}
