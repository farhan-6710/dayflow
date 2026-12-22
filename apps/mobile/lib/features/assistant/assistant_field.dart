import 'package:material_ui/material_ui.dart';

import 'package:dayflow/constants/brand_manifest.dart';
import 'package:dayflow/features/assistant/send_button.dart';
import 'package:dayflow/theme/app_palette.dart';
import 'package:dayflow/theme/app_text_styles.dart';

/// Where the question is typed: up to five lines, as tall as the send button
/// with its text in the middle. The keyboard's send key sends.
class AssistantField extends StatelessWidget {
  const AssistantField({
    super.key,
    required this.controller,
    required this.focus,
    required this.onSend,
  });

  static const _maxLength = 2000;

  final TextEditingController controller;
  final FocusNode focus;
  final VoidCallback onSend;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return TextField(
      controller: controller,
      focusNode: focus,
      minLines: 1,
      maxLines: 5,
      maxLength: _maxLength,
      textCapitalization: TextCapitalization.sentences,
      textInputAction: TextInputAction.send,
      // As tall as the button, with the text in the middle: a 22 point line
      // and 10 above and below fill the button's 42
      textAlignVertical: TextAlignVertical.center,
      onSubmitted: (_) => onSend(),
      // Keeps the keyboard up after sending
      onEditingComplete: () {},
      style: AppTextStyles.chatInput.copyWith(color: palette.foreground),
      decoration: InputDecoration(
        hintText: 'Ask ${BrandManifest.assistantName} anything…',
        hintStyle: AppTextStyles.chatInput.copyWith(
          color: palette.mutedForeground,
        ),
        counterText: '',
        isDense: true,
        filled: false,
        enabledBorder: InputBorder.none,
        focusedBorder: InputBorder.none,
        constraints: const BoxConstraints(minHeight: SendButton.size),
        contentPadding: const EdgeInsets.symmetric(vertical: 10),
      ),
    );
  }
}
