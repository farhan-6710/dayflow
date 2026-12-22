import 'package:dayflow/constants/brand_manifest.dart';
import 'package:dayflow/features/assistant/assistant_chat.dart';
import 'package:dayflow/features/assistant/assistant_logo.dart';
import 'package:dayflow/features/assistant/online_dot.dart';
import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/theme/app_palette.dart';
import 'package:dayflow/theme/app_text_styles.dart';
import 'package:dayflow/widgets/app_icon_button.dart';
import 'package:material_ui/material_ui.dart';

/// The top of the chat: close, Flowy with what it is doing now, and New chat.
class AssistantHeader extends StatelessWidget {
  const AssistantHeader({super.key, required this.chat});

  final AssistantChat chat;

  static const _status = {
    AssistantStatus.idle: 'Online',
    AssistantStatus.thinking: 'Thinking…',
    AssistantStatus.streaming: 'Typing…',
  };

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: palette.card,
        border: Border(bottom: BorderSide(color: palette.border)),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(AppSpace.xs, 6, AppSpace.sm, 6),
          child: ListenableBuilder(
            listenable: chat,
            builder: (context, _) => Row(
              spacing: AppSpace.sm,
              children: [
                AppIconButton(
                  icon: Icons.keyboard_arrow_down_rounded,
                  size: 28,
                  label: 'Close',
                  onPressed: () => Navigator.of(context).maybePop(),
                ),
                Container(
                  width: 40,
                  height: 40,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: palette.background,
                    borderRadius: BorderRadius.circular(AppRadius.control),
                    border: Border.all(color: palette.border),
                  ),
                  child: AssistantLogo(
                    color: palette.brandText,
                    isActive: chat.isAnswering,
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        BrandManifest.assistantName,
                        style: AppTextStyles.cardTitle.copyWith(
                          color: palette.foreground,
                        ),
                      ),
                      Row(
                        spacing: 6,
                        children: [
                          OnlineDot(color: palette.success),
                          Semantics(
                            liveRegion: true,
                            child: Text(
                              _status[chat.status]!,
                              style: AppTextStyles.caption.copyWith(
                                color: palette.mutedForeground,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                if (chat.messages.isNotEmpty)
                  AppIconButton(
                    icon: Icons.refresh_rounded,
                    label: 'Start a new chat',
                    onPressed: chat.reset,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
