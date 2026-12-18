import 'package:material_ui/material_ui.dart';

import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/theme/app_palette.dart';
import 'package:dayflow/theme/app_text_styles.dart';
import 'package:dayflow/widgets/app_toast.dart';

/// A text field with Send, or Save and Cancel while editing: the chat and the
/// private notes about a client.
class MessageComposer extends StatefulWidget {
  const MessageComposer({
    super.key,
    required this.initialText,
    required this.isEditing,
    required this.hint,
    required this.onSend,
    required this.onCancel,
  });

  final String initialText;
  final bool isEditing;

  final String hint;

  /// Saves the trimmed, non-empty text and says whether it worked. A text
  /// that could not be saved stays in the field.
  final Future<bool> Function(String text) onSend;
  final VoidCallback onCancel;

  @override
  State<MessageComposer> createState() => _MessageComposerState();
}

class _MessageComposerState extends State<MessageComposer> {
  late final _text = TextEditingController(text: widget.initialText);
  bool _busy = false;

  /// The server's limit for one message.
  static const _maxLength = 4000;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final text = _text.text.trim();
    if (text.isEmpty) {
      showAppToast(context, 'Write something first');
      return;
    }
    setState(() => _busy = true);
    final sent = await widget.onSend(text);
    if (!mounted) return;
    if (sent) _text.clear();
    setState(() => _busy = false);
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
            maxLength: _maxLength,
            // The limit only needs to hold, not to show.
            buildCounter: (
              _, {
              required currentLength,
              required isFocused,
              maxLength,
            }) => null,
            style: AppTextStyles.body.copyWith(color: palette.foreground),
            decoration: InputDecoration(
              hintText: widget.hint,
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
          tooltip: widget.isEditing ? 'Save' : 'Send',
          onPressed: _busy ? null : _send,
          icon: Icon(
            widget.isEditing ? Icons.check_rounded : Icons.send_rounded,
          ),
        ),
      ],
    );
  }
}
