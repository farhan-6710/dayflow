import 'package:dayflow/features/assistant/assistant_logo.dart';
import 'package:dayflow/theme/app_palette.dart';
import 'package:dayflow/widgets/toast/app_toast.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// A bubble. A long press copies its text.
class Bubble extends StatelessWidget {
  const Bubble({
    super.key,
    required this.text,
    required this.isMine,
    required this.child,
  });

  final String text;
  final bool isMine;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    const round = Radius.circular(18);
    return GestureDetector(
      onLongPress: () {
        HapticFeedback.mediumImpact();
        Clipboard.setData(ClipboardData(text: text));
        showAppToast(context, 'Copied');
      },
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.sizeOf(context).width * 0.8,
        ),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: isMine ? palette.brand : palette.card,
            border: isMine ? null : Border.all(color: palette.border),
            borderRadius: BorderRadius.only(
              topLeft: round,
              topRight: round,
              bottomLeft: isMine ? round : const Radius.circular(6),
              bottomRight: isMine ? const Radius.circular(6) : round,
            ),
          ),
          child: child,
        ),
      ),
    );
  }
}

/// Flowy's mark beside its bubble.
class AssistantAvatar extends StatelessWidget {
  const AssistantAvatar({super.key});

  @override
  Widget build(BuildContext context) => Container(
    width: 28,
    height: 28,
    alignment: Alignment.center,
    decoration: BoxDecoration(
      color: context.palette.card,
      shape: BoxShape.circle,
      border: Border.all(color: context.palette.border),
    ),
    child: AssistantLogo(size: 17, color: context.palette.brandText),
  );
}
