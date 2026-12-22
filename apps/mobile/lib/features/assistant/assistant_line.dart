import 'package:dayflow/features/assistant/typing_caret.dart';
import 'package:dayflow/theme/app_palette.dart';
import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';

/// One line of Flowy's answer: its **bold** words and [links](...), a "- " at
/// the start makes it a list item. [hasCaret] ends it with the typing caret.
class AssistantLine extends StatelessWidget {
  const AssistantLine(
    this.raw, {
    super.key,
    required this.style,
    required this.hasCaret,
    required this.onLink,
  });

  static final _inline = RegExp(r'\*\*(.+?)\*\*|\[([^\]]+)\]\(([^)\s]+)\)');
  static final _bullet = RegExp(r'^\s*[-*] ');

  final String raw;
  final TextStyle style;
  final bool hasCaret;

  /// Makes the tap of a link. Its owner disposes of it.
  final TapGestureRecognizer Function(String link) onLink;

  List<InlineSpan> _spans(String line, Color linkColor) {
    final spans = <InlineSpan>[];
    var at = 0;
    for (final match in _inline.allMatches(line)) {
      spans.add(TextSpan(text: line.substring(at, match.start)));
      final bold = match[1];
      if (bold != null) {
        spans.add(
          TextSpan(
            text: bold,
            style: style.copyWith(fontWeight: FontWeight.w700),
          ),
        );
      } else {
        spans.add(
          TextSpan(
            text: match[2],
            recognizer: onLink(match[3]!),
            style: style.copyWith(
              color: linkColor,
              decoration: TextDecoration.underline,
              decorationColor: linkColor,
            ),
          ),
        );
      }
      at = match.end;
    }
    return [...spans, TextSpan(text: line.substring(at))];
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final bullet = _bullet.firstMatch(raw);
    final line = bullet == null ? raw : raw.substring(bullet.end);
    if (line.trim().isEmpty && !hasCaret) return const SizedBox(height: 4);
    final words = Text.rich(
      TextSpan(
        style: style,
        children: [
          ..._spans(line, palette.brandText),
          if (hasCaret) const WidgetSpan(child: TypingCaret()),
        ],
      ),
    );
    if (bullet == null) return words;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('•  ', style: style.copyWith(color: palette.brandText)),
        Expanded(child: words),
      ],
    );
  }
}
