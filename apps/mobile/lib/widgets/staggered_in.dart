import 'package:material_ui/material_ui.dart';

/// The [index]th of a few parts that come in one after the other: it fades
/// in and rises a little after the one before, as [animation] runs.
class StaggeredIn extends StatelessWidget {
  const StaggeredIn({
    super.key,
    required this.animation,
    required this.index,
    required this.child,
  });

  /// How far apart two parts start, as a share of [animation].
  static const _gap = 0.12;

  final Animation<double> animation;
  final int index;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final start = (index * _gap).clamp(0.0, 0.5);
    final shown = CurvedAnimation(
      parent: animation,
      curve: Interval(start, start + 0.5, curve: Curves.easeOutCubic),
    );
    return FadeTransition(
      opacity: shown,
      child: SlideTransition(
        position: Tween(
          begin: const Offset(0, 0.2),
          end: Offset.zero,
        ).animate(shown),
        child: child,
      ),
    );
  }
}
