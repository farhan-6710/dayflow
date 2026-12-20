import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart';

import 'package:dayflow/features/assistant/assistant_line.dart';
import 'package:dayflow/theme/app_palette.dart';
import 'package:dayflow/theme/app_text_styles.dart';

/// Flowy's answer with its **bold** words, "- " lists and [links](...). While
/// [isLive], it types out a few letters a frame, so text that arrives in big
/// pieces still reads as typing, as on web (`useTypewriter`).
class AssistantText extends StatefulWidget {
  const AssistantText({
    super.key,
    required this.text,
    required this.isLive,
    required this.onLink,
  });

  final String text;
  final bool isLive;
  final ValueChanged<String> onLink;

  @override
  State<AssistantText> createState() => _AssistantTextState();
}

class _AssistantTextState extends State<AssistantText>
    with SingleTickerProviderStateMixin {
  /// Each frame shows this share of what is still hidden, at least a letter.
  static const _catchUpFrames = 30;

  late final Ticker _ticker = createTicker(_type);
  late int _shown = widget.isLive ? 0 : _length;
  final _taps = <TapGestureRecognizer>[];

  int get _length => widget.text.characters.length;

  @override
  void initState() {
    super.initState();
    if (_shown < _length) _ticker.start();
  }

  @override
  void didUpdateWidget(AssistantText old) {
    super.didUpdateWidget(old);
    if (_shown < _length && !_ticker.isActive) _ticker.start();
  }

  void _type(Duration _) {
    final hidden = _length - _shown;
    if (hidden <= 0) return _ticker.stop();
    setState(() => _shown += math.max(1, (hidden / _catchUpFrames).ceil()));
  }

  @override
  void dispose() {
    _ticker.dispose();
    _forgetTaps();
    super.dispose();
  }

  void _forgetTaps() {
    for (final tap in _taps) {
      tap.dispose();
    }
    _taps.clear();
  }

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) _shown = _length;
    final style = AppTextStyles.body.copyWith(
      color: context.palette.foreground,
    );
    final text = widget.text.characters.take(_shown).toString();
    final isTyping = widget.isLive || _shown < _length;
    final lines = text.split('\n');
    _forgetTaps();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 2,
      children: [
        for (final (index, raw) in lines.indexed)
          AssistantLine(
            raw,
            style: style,
            hasCaret: isTyping && index == lines.length - 1,
            onLink: (link) {
              final tap = TapGestureRecognizer()
                ..onTap = () => widget.onLink(link);
              _taps.add(tap);
              return tap;
            },
          ),
      ],
    );
  }
}
