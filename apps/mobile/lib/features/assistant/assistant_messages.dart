import 'package:dayflow/features/assistant/assistant_bubbles.dart';
import 'package:dayflow/features/assistant/assistant_chat.dart';
import 'package:dayflow/features/assistant/error_note.dart';
import 'package:dayflow/features/assistant/message_fade_in.dart';
import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/theme/app_palette.dart';
import 'package:material_ui/material_ui.dart';

/// The conversation, the newest at the bottom. The list is upside down, so it
/// stays on the newest line as an answer grows. Scrolled up to read, a button
/// leads back down.
class AssistantMessages extends StatefulWidget {
  const AssistantMessages({
    super.key,
    required this.chat,
    required this.onRetry,
    required this.onLink,
  });

  final AssistantChat chat;
  final VoidCallback onRetry;
  final ValueChanged<String> onLink;

  @override
  State<AssistantMessages> createState() => _AssistantMessagesState();
}

class _AssistantMessagesState extends State<AssistantMessages> {
  static const _farFromEnd = 240.0;

  final _scroll = ScrollController();
  bool _isFar = false;
  int _count = 0;

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _toEnd() => _scroll.animateTo(
    0,
    duration: const Duration(milliseconds: 300),
    curve: Curves.easeOutCubic,
  );

  @override
  Widget build(BuildContext context) {
    final chat = widget.chat;
    final error = chat.error;
    // A new question always brings the newest line back into view
    final messages = chat.messages;
    if (messages.length > _count &&
        messages.last.isUser &&
        _scroll.hasClients) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _toEnd());
    }
    _count = messages.length;
    final rows = <Widget>[
      for (final message in messages)
        MessageFadeIn(
          key: ValueKey(message.id),
          child: message.isUser
              ? UserBubble(text: message.text)
              : ReplyBubble(
                  text: message.text,
                  isLive: message.id == chat.liveId,
                  onLink: widget.onLink,
                ),
        ),
      if (chat.status == AssistantStatus.thinking)
        const MessageFadeIn(key: ValueKey('thinking'), child: ThinkingBubble()),
      if (error != null)
        MessageFadeIn(
          key: ValueKey('error $error'),
          child: ErrorNote(message: error, onRetry: widget.onRetry),
        ),
    ];
    return Stack(
      children: [
        NotificationListener<ScrollUpdateNotification>(
          onNotification: (note) {
            final isFar = note.metrics.pixels > _farFromEnd;
            if (isFar != _isFar) setState(() => _isFar = isFar);
            return false;
          },
          child: ListView.separated(
            controller: _scroll,
            reverse: true,
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: const EdgeInsets.all(AppSpace.lg),
            itemCount: rows.length,
            separatorBuilder: (_, _) => const SizedBox(height: AppSpace.md),
            itemBuilder: (_, index) => rows[rows.length - 1 - index],
          ),
        ),
        Positioned(
          right: AppSpace.lg,
          bottom: AppSpace.md,
          child: AnimatedScale(
            scale: _isFar ? 1 : 0,
            duration: const Duration(milliseconds: 180),
            child: IconButton.filledTonal(
              tooltip: 'Go to the newest',
              style: IconButton.styleFrom(
                backgroundColor: context.palette.card,
                side: BorderSide(color: context.palette.border),
              ),
              onPressed: _toEnd,
              icon: const Icon(Icons.arrow_downward_rounded),
            ),
          ),
        ),
      ],
    );
  }
}
