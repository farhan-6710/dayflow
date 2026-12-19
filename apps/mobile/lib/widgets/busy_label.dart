import 'package:material_ui/material_ui.dart';

/// The label of a button, or a spinner while its save is running.
class BusyLabel extends StatelessWidget {
  const BusyLabel(this.text, {super.key, required this.isBusy});

  final String text;
  final bool isBusy;

  @override
  Widget build(BuildContext context) => isBusy
      ? SizedBox.square(
          dimension: 20,
          child: CircularProgressIndicator(
            strokeWidth: 2,
            semanticsLabel: text,
          ),
        )
      : Text(text);
}
