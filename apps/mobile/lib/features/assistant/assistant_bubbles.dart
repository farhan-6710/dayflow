import 'package:material_ui/material_ui.dart';

import 'package:dayflow/constants/brand_manifest.dart';
import 'package:dayflow/features/assistant/assistant_text.dart';
import 'package:dayflow/features/assistant/thinking_dots.dart';
import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/theme/app_palette.dart';
import 'package:dayflow/theme/app_text_styles.dart';
import 'package:dayflow/features/assistant/bubble.dart';

/// What the user asked, on the right in orange.
class UserBubble extends StatelessWidget {
  const UserBubble({super.key, required this.text});

  final String text;

  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.centerRight,
    child: Bubble(
      text: text,
      isMine: true,
      child: Text(
        text,
        style: AppTextStyles.body.copyWith(color: context.palette.onBrand),
      ),
    ),
  );
}

/// Flowy's answer, on the left. [isLive] types it out as it arrives.
class ReplyBubble extends StatelessWidget {
  const ReplyBubble({
    super.key,
    required this.text,
    required this.isLive,
    required this.onLink,
  });

  final String text;
  final bool isLive;
  final ValueChanged<String> onLink;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.end,
    spacing: AppSpace.sm,
    children: [
      const AssistantAvatar(),
      Flexible(
        child: Bubble(
          text: text,
          isMine: false,
          child: AssistantText(text: text, isLive: isLive, onLink: onLink),
        ),
      ),
    ],
  );
}

/// The dots while Flowy thinks.
class ThinkingBubble extends StatelessWidget {
  const ThinkingBubble({super.key});

  @override
  Widget build(BuildContext context) => Semantics(
    label: '${BrandManifest.assistantName} is thinking',
    child: const Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      spacing: AppSpace.sm,
      children: [
        AssistantAvatar(),
        Bubble(text: '', isMine: false, child: ThinkingDots()),
      ],
    ),
  );
}
