import 'package:material_ui/material_ui.dart';

import 'package:dayflow/theme/app_palette.dart';

/// Orange arrow to send; a square to stop while Flowy answers.
class SendButton extends StatelessWidget {
  const SendButton({
    super.key,
    required this.isBusy,
    required this.canSend,
    required this.onSend,
    required this.onStop,
  });

  static const double size = 42;

  final bool isBusy;
  final bool canSend;
  final VoidCallback onSend;
  final VoidCallback onStop;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final isOn = isBusy || canSend;
    return IconButton(
      tooltip: isBusy ? 'Stop' : 'Send',
      onPressed: isBusy ? onStop : (canSend ? onSend : null),
      style: IconButton.styleFrom(
        fixedSize: const Size.square(size),
        // The box around it is the tap area, so no space is added outside
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        padding: EdgeInsets.zero,
        backgroundColor: isBusy
            ? palette.foreground
            : (isOn ? palette.brand : palette.secondary),
        disabledBackgroundColor: palette.secondary,
      ),
      icon: AnimatedSwitcher(
        duration: const Duration(milliseconds: 180),
        transitionBuilder: (child, animation) =>
            ScaleTransition(scale: animation, child: child),
        child: Icon(
          isBusy ? Icons.stop_rounded : Icons.arrow_upward_rounded,
          key: ValueKey(isBusy),
          color: isBusy
              ? palette.background
              : (isOn ? palette.onBrand : palette.mutedForeground),
        ),
      ),
    );
  }
}
