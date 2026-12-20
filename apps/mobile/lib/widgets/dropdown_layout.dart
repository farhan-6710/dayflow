import 'package:material_ui/material_ui.dart';

/// Puts the panel under or above the button, inside the screen.
class DropdownLayout extends SingleChildLayoutDelegate {
  const DropdownLayout({
    required this.button,
    required this.screen,
    required this.opensUp,
    required this.isRight,
    required this.matchWidth,
  });

  static const _gap = 4.0;
  static const _minWidth = 184.0;
  static const _maxHeight = 340.0;

  final Rect button;
  final Rect screen;
  final bool opensUp;
  final bool isRight;
  final bool matchWidth;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) {
    final room = opensUp
        ? button.top - screen.top
        : screen.bottom - button.bottom;
    return BoxConstraints(
      minWidth: matchWidth ? button.width : _minWidth,
      maxWidth: matchWidth ? button.width : screen.width,
      maxHeight: (room - _gap).clamp(0, _maxHeight),
    );
  }

  @override
  Offset getPositionForChild(Size size, Size childSize) {
    final left = isRight ? button.right - childSize.width : button.left;
    return Offset(
      left.clamp(screen.left, screen.right - childSize.width),
      opensUp ? button.top - _gap - childSize.height : button.bottom + _gap,
    );
  }

  @override
  bool shouldRelayout(DropdownLayout old) =>
      old.button != button || old.screen != screen;
}
