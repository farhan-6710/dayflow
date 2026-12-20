import 'package:flutter/widgets.dart';

import 'package:dayflow/theme/app_motion.dart';

/// Tells the content of a main page whether that page is the open one.
class ActivePage extends InheritedWidget {
  const ActivePage({super.key, required this.isActive, required super.child});

  final bool isActive;

  static bool? of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<ActivePage>()?.isActive;

  @override
  bool updateShouldNotify(ActivePage old) => isActive != old.isActive;
}

/// Around what a tab shows: it fades in and rises each time [tab] changes, as
/// on web (`TabReveal`). Without a [tab] it does so when its main page opens.
/// Nothing inside is rebuilt, so what was typed stays.
class TabReveal extends StatefulWidget {
  const TabReveal({super.key, this.tab, required this.child});

  final Object? tab;
  final Widget child;

  @override
  State<TabReveal> createState() => _TabRevealState();
}

class _TabRevealState extends State<TabReveal>
    with SingleTickerProviderStateMixin {
  static const _rise = 12.0;
  late final _controller = AnimationController(vsync: this, value: 1);
  late final _shown = CurvedAnimation(
    parent: _controller,
    curve: AppMotion.slideCurve,
  );
  bool? _wasActive;

  void _play() {
    _controller.duration = AppMotion.revealOf(context);
    _controller.forward(from: 0);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (widget.tab != null) return;
    final isActive = ActivePage.of(context);
    if (_wasActive == false && isActive == true) _play();
    _wasActive = isActive;
  }

  @override
  void didUpdateWidget(TabReveal old) {
    super.didUpdateWidget(old);
    if (widget.tab != old.tab) _play();
  }

  @override
  void dispose() {
    _shown.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FadeTransition(
    opacity: _shown,
    child: AnimatedBuilder(
      animation: _shown,
      builder: (context, child) => Transform.translate(
        offset: Offset(0, _rise * (1 - _shown.value)),
        child: child,
      ),
      child: widget.child,
    ),
  );
}
