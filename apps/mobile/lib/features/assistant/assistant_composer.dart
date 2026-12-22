import 'package:dayflow/features/assistant/assistant_chat.dart';
import 'package:dayflow/features/assistant/assistant_field.dart';
import 'package:dayflow/features/assistant/send_button.dart';
import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/theme/app_palette.dart';
import 'package:material_ui/material_ui.dart';

/// The box to ask in. It grows to five lines; the keyboard's send key or the
/// round button sends, and the keyboard stays up for the next question. While
/// Flowy answers, the button stops it instead.
class AssistantComposer extends StatefulWidget {
  const AssistantComposer({
    super.key,
    required this.chat,
    required this.onSend,
  });

  final AssistantChat chat;
  final ValueChanged<String> onSend;

  @override
  State<AssistantComposer> createState() => _AssistantComposerState();
}

class _AssistantComposerState extends State<AssistantComposer> {
  final _text = TextEditingController();
  final _focus = FocusNode();

  @override
  void dispose() {
    _text.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _send() {
    final question = _text.text.trim();
    if (question.isEmpty || widget.chat.isAnswering) return;
    widget.onSend(question);
    _text.clear();
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return SafeArea(
      top: false,
      minimum: const EdgeInsets.fromLTRB(
        AppSpace.md,
        AppSpace.sm,
        AppSpace.md,
        AppSpace.md,
      ),
      child: ListenableBuilder(
        listenable: Listenable.merge([widget.chat, _text, _focus]),
        builder: (context, _) {
          final isAnswering = widget.chat.isAnswering;
          final canSend = _text.text.trim().isNotEmpty && !isAnswering;
          return AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            padding: const EdgeInsets.fromLTRB(AppSpace.lg, 5, 5, 5),
            decoration: BoxDecoration(
              color: palette.card,
              borderRadius: BorderRadius.circular(26),
              border: Border.all(
                color: _focus.hasFocus
                    ? palette.mutedForeground
                    : palette.border,
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: AssistantField(
                    controller: _text,
                    focus: _focus,
                    onSend: _send,
                  ),
                ),
                SendButton(
                  isAnswering: isAnswering,
                  canSend: canSend,
                  onSend: _send,
                  onStop: widget.chat.stop,
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
