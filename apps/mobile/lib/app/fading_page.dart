import 'package:material_ui/material_ui.dart';

import 'package:dayflow/data/app_data.dart';

/// Keeps a page mounted while it fades in or out, so it holds its state between
/// tabs. Hidden pages ignore taps, stay out of screen readers and pause
/// animations. The fade skips under reduced motion or with Page transitions off.
class FadingPage extends StatelessWidget {
  const FadingPage({super.key, required this.active, required this.child});

  final bool active;
  final Widget child;

  static const _fade = Duration(milliseconds: 160);

  @override
  Widget build(BuildContext context) {
    final settings = AppDataScope.of(context).account.settings;
    return ValueListenableBuilder(
      valueListenable: settings,
      builder: (context, value, _) {
        final still =
            MediaQuery.disableAnimationsOf(context) || !value.pageTransitions;
        return AnimatedOpacity(
          opacity: active ? 1 : 0,
          duration: still ? Duration.zero : _fade,
          child: IgnorePointer(
            ignoring: !active,
            child: ExcludeSemantics(
              excluding: !active,
              child: TickerMode(enabled: active, child: child),
            ),
          ),
        );
      },
    );
  }
}
