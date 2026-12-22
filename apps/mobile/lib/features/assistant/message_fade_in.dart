import 'package:material_ui/material_ui.dart';

/// Fades in and rises once, when it first shows.
class MessageFadeIn extends StatefulWidget {
  const MessageFadeIn({super.key, required this.child});

  final Widget child;

  @override
  State<MessageFadeIn> createState() => _MessageFadeInState();
}

class _MessageFadeInState extends State<MessageFadeIn>
    with SingleTickerProviderStateMixin {
  late final _show = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 260),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _show.value = 1;
    } else {
      _show.forward();
    }
  }

  @override
  void dispose() {
    _show.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final eased = CurvedAnimation(parent: _show, curve: Curves.easeOutCubic);
    return FadeTransition(
      opacity: eased,
      child: SlideTransition(
        position: Tween(
          begin: const Offset(0, 0.25),
          end: Offset.zero,
        ).animate(eased),
        child: widget.child,
      ),
    );
  }
}
