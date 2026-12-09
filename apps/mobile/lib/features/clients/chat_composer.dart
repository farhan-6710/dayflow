import 'package:material_ui/material_ui.dart';

import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/theme/app_palette.dart';
import 'package:dayflow/theme/app_text_styles.dart';
import 'package:dayflow/widgets/app_toast.dart';

/// The message field with Send (or Save and Cancel while editing).
class ChatComposer extends StatefulWidget {
  const ChatComposer({
    super.key,
    required this.initialText,
    required this.isEditing,
    required this.onSend,
    required this.onCancel,
  });

  final String initialText;
  final bool isEditing;

  /// Gets the trimmed, non-empty text.
  final ValueChanged<String> onSend;
  final VoidCallback onCancel;

  @override
  State<ChatComposer> createState() => _ChatComposerState();
}

class _ChatComposerState extends State<ChatComposer> {
  late final _text = TextEditingController(text: widget.initialText);

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _send() {
    final text = _text.text.trim();
    if (text.isEmpty) {
      showAppToast(context, 'Write a message first');
      return;
    }
    widget.onSend(text);
    _text.clear();
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      spacing: AppSpace.xs,
      children: [
        Expanded(
          child: TextField(
            controller: _text,
            minLines: 1,
            maxLines: 5,
            style: AppTextStyles.body.copyWith(color: palette.foreground),
            decoration: InputDecoration(
              hintText: widget.isEditing
                  ? 'Edit your message'
                  : 'Write a message',
              contentPadding: const EdgeInsets.all(AppSpace.md),
            ),
          ),
        ),
        if (widget.isEditing)
          IconButton(
            tooltip: 'Cancel editing',
            onPressed: widget.onCancel,
            icon: Icon(Icons.close_rounded, color: palette.foreground),
          ),
        IconButton.filled(
          tooltip: widget.isEditing ? 'Save message' : 'Send message',
          onPressed: _send,
          icon: Icon(
            widget.isEditing ? Icons.check_rounded : Icons.send_rounded,
          ),
        ),
      ],
    );
  }
}
