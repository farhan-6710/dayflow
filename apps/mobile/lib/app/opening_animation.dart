import 'package:dayflow/app/animated_logo.dart';
import 'package:dayflow/constants/app_assets.dart';
import 'package:dayflow/theme/app_palette.dart';
import 'package:material_ui/material_ui.dart';

/// The opening animation, as on web (`OpeningAnimation`): closed shutters with the logo
/// on them, which then slide apart over the app. The app loads behind them. It
/// plays once when the app starts, and not at all with reduced motion.
class OpeningAnimation extends StatefulWidget {
  const OpeningAnimation({super.key, required this.child});

  final Widget child;

  @override
  State<OpeningAnimation> createState() => _OpeningAnimationState();
}

class _OpeningAnimationState extends State<OpeningAnimation>
    with SingleTickerProviderStateMixin {
  static const _open = Interval(1000 / 1800, 1, curve: Cubic(0.76, 0, 0.24, 1));

  late final _time = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1800),
  );
  bool _hasStarted = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_hasStarted) return;
    _hasStarted = true;
    _start();
  }

  /// The logo is read first, so it never pops in late.
  Future<void> _start() async {
    if (MediaQuery.disableAnimationsOf(context)) {
      _time.value = 1;
      return;
    }
    final logo = AppAssets.logoFor(Theme.of(context).brightness);
    await precacheImage(AssetImage(logo), context);
    if (mounted) _time.forward();
  }

  @override
  void dispose() {
    _time.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Stack(
    fit: StackFit.expand,
    children: [
      widget.child,
      AnimatedBuilder(
        animation: _time,
        builder: (context, _) {
          if (_time.isCompleted) return const SizedBox.shrink();
          final opened = _open.transform(_time.value);
          return IgnorePointer(
            child: ExcludeSemantics(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  _Shutter(isTop: true, opened: opened),
                  _Shutter(isTop: false, opened: opened),
                  AnimatedLogo(time: _time),
                ],
              ),
            ),
          );
        },
      ),
    ],
  );
}

/// One half of the screen, which slides out at its own edge.
class _Shutter extends StatelessWidget {
  const _Shutter({required this.isTop, required this.opened});

  final bool isTop;

  /// From 0, closed, to 1.
  final double opened;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final line = BorderSide(
      color: opened == 0 ? palette.background : palette.border,
    );
    return Align(
      alignment: isTop ? Alignment.topCenter : Alignment.bottomCenter,
      child: FractionalTranslation(
        translation: Offset(0, isTop ? -opened : opened),
        child: FractionallySizedBox(
          heightFactor: 0.5,
          widthFactor: 1,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: palette.background,
              border: isTop ? Border(bottom: line) : Border(top: line),
            ),
          ),
        ),
      ),
    );
  }
}
