import 'dart:async';

import 'package:dayflow/widgets/toast/toast_card.dart';
import 'package:dayflow/widgets/toast/toast_content.dart';
import 'package:material_ui/material_ui.dart';

/// Slides the toast in from the top and out again. It leaves by itself unless
/// it is loading, or on a tap.
class ToastHost extends StatefulWidget {
  const ToastHost({super.key, required this.content, required this.onGone});

  final ValueNotifier<ToastContent?> content;
  final VoidCallback onGone;

  @override
  State<ToastHost> createState() => _ToastHostState();
}

class _ToastHostState extends State<ToastHost>
    with SingleTickerProviderStateMixin {
  late final _move = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 260),
    reverseDuration: const Duration(milliseconds: 200),
  );
  Timer? _timer;
  late ToastContent? _shown = widget.content.value;

  @override
  void initState() {
    super.initState();
    widget.content.addListener(_changed);
    // MediaQuery is ready after the first frame
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _changed();
    });
  }

  void _changed() {
    final next = widget.content.value;
    _timer?.cancel();
    if (next == null) {
      _hide();
      return;
    }
    setState(() => _shown = next);
    if (_isStill) {
      _move.value = 1;
    } else {
      _move.forward();
    }
    if (next.kind == ToastKind.loading) return;
    final seconds = next.kind == ToastKind.failed ? 4 : 2;
    _timer = Timer(Duration(seconds: seconds), _hide);
  }

  /// No motion when the phone asks for less of it.
  bool get _isStill => MediaQuery.disableAnimationsOf(context);

  Future<void> _hide() async {
    _timer?.cancel();
    if (_isStill) {
      _move.value = 0;
    } else {
      try {
        await _move.reverse().orCancel;
      } on TickerCanceled {
        return;
      }
    }
    if (mounted) widget.onGone();
  }

  @override
  void dispose() {
    _timer?.cancel();
    widget.content.removeListener(_changed);
    _move.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final shown = _shown;
    if (shown == null) return const SizedBox.shrink();
    final eased = CurvedAnimation(
      parent: _move,
      curve: Curves.easeOutCubic,
      reverseCurve: Curves.easeInCubic,
    );
    return SafeArea(
      child: Align(
        alignment: Alignment.topCenter,
        child: FadeTransition(
          opacity: eased,
          child: SlideTransition(
            position: Tween(
              begin: const Offset(0, -0.6),
              end: Offset.zero,
            ).animate(eased),
            child: ToastCard(
              content: shown,
              onTap: shown.kind == ToastKind.loading ? null : _hide,
            ),
          ),
        ),
      ),
    );
  }
}
