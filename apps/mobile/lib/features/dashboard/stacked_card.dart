import 'package:material_ui/material_ui.dart';

/// Puts a card at its place in a stack. While the front one leaves, the others
/// move one place forward.
class StackedCard extends StatelessWidget {
  const StackedCard({
    super.key,
    required this.depth,
    required this.isNew,
    required this.gone,
    required this.side,
    required this.child,
  });

  /// How far each card sticks out below the one in front of it.
  static const step = 8.0;

  /// The front card stays solid until here, so no text shows through it.
  static const _fadeFrom = 0.7;

  /// 0 is in front.
  final int depth;

  /// The last one, which only appears once the front one leaves.
  final bool isNew;

  /// How far the front card is gone, from 0 to 1, and to which side (-1 or 1).
  final double gone;
  final double side;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (depth == 0) {
      return Opacity(
        opacity: 1 - const Interval(_fadeFrom, 1).transform(gone.clamp(0, 1)),
        child: FractionalTranslation(
          translation: Offset(side * gone * 1.1, 0),
          child: Transform.rotate(angle: side * gone * 0.06, child: child),
        ),
      );
    }
    final level = depth - gone;
    return Opacity(
      opacity: isNew ? gone.clamp(0, 1) : 1,
      child: Transform.translate(
        offset: Offset(0, level * step),
        child: Transform.scale(
          scale: 1 - level * 0.05,
          alignment: Alignment.bottomCenter,
          // Only the front card is read out
          child: ExcludeSemantics(child: child),
        ),
      ),
    );
  }
}
