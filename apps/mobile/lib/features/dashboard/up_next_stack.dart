import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'package:dayflow/features/dashboard/home_queries.dart';
import 'package:dayflow/features/dashboard/stacked_card.dart';
import 'package:dayflow/features/dashboard/up_next_item.dart';

/// A stack of cards, the next thing in front. A tap or a swipe sends the front
/// card away, the one behind it comes forward, and the first returns at the end.
class UpNextStack extends StatefulWidget {
  const UpNextStack({super.key, required this.items, required this.now});

  final List<ComingItem> items;
  final DateTime now;

  @override
  State<UpNextStack> createState() => _UpNextStackState();
}

class _UpNextStackState extends State<UpNextStack>
    with SingleTickerProviderStateMixin {
  static const _maxVisible = 3;

  /// A swipe past this part of the width, or this fast, sends the card away.
  static const _farEnough = 0.3;
  static const _fastEnough = 500.0;

  /// How far the front card is gone, from 0 to 1.
  late final _gone = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 420),
  );
  int _index = 0;

  /// Where the front card goes: -1 is left, 1 is right.
  double _side = -1;

  @override
  void dispose() {
    _gone.dispose();
    super.dispose();
  }

  Future<void> _sendAway() async {
    HapticFeedback.selectionClick();
    await _gone.animateTo(1, curve: Curves.easeOutCubic);
    if (!mounted) return;
    setState(() => _index = (_index + 1) % widget.items.length);
    _gone.value = 0;
  }

  void _tap() {
    if (_gone.isAnimating) return;
    _side = -1;
    _sendAway();
  }

  void _drag(DragUpdateDetails details) {
    if (_gone.isAnimating) return;
    final moved = _side * _gone.value + details.primaryDelta! / _width;
    _side = moved < 0 ? -1 : 1;
    _gone.value = moved.abs();
  }

  void _dragEnd(DragEndDetails details) {
    if (_gone.isAnimating) return;
    final isFast = details.primaryVelocity! * _side > _fastEnough;
    if (_gone.value > _farEnough || isFast) {
      _sendAway();
    } else {
      _gone.animateBack(0, curve: Curves.easeOutCubic);
    }
  }

  double get _width => context.size!.width;

  @override
  Widget build(BuildContext context) {
    final items = widget.items;
    final visible = math.min(items.length, _maxVisible);
    final hasMore = visible > 1;
    return Semantics(
      button: hasMore,
      child: GestureDetector(
        onTap: hasMore ? _tap : null,
        onHorizontalDragUpdate: hasMore ? _drag : null,
        onHorizontalDragEnd: hasMore ? _dragEnd : null,
        child: Padding(
          padding: EdgeInsets.only(bottom: (visible - 1) * StackedCard.step),
          child: AnimatedBuilder(
            animation: _gone,
            builder: (context, _) => Stack(
              clipBehavior: Clip.none,
              children: [
                // From the back to the front
                for (var depth = hasMore ? visible : 0; depth >= 0; depth--)
                  StackedCard(
                    depth: depth,
                    isNew: depth == visible,
                    gone: _gone.value,
                    side: _side,
                    child: UpNextItem(
                      item: items[(_index + depth) % items.length],
                      index: (_index + depth) % items.length,
                      count: items.length,
                      now: widget.now,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
