import 'package:material_ui/material_ui.dart';

import 'package:dayflow/data/app_data.dart';
import 'package:dayflow/widgets/tab_reveal.dart';

/// Keeps a page mounted while it fades in or out, so it holds its state between
/// tabs. Hidden pages ignore taps, stay out of screen readers and pause
/// animations. The fade skips under reduced motion or with Page transitions off.
class FadingPage extends StatelessWidget {
  const FadingPage({super.key, required this.active, required this.child});

  final bool active;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final pageTransitions = AppDataScope.of(context).pageTransitions;
    return ListenableBuilder(
      listenable: pageTransitions,
      builder: (context, _) {
        final isOff = !(pageTransitions.data ?? true);
        return AnimatedOpacity(
          opacity: active ? 1 : 0,
          duration: isOff || MediaQuery.disableAnimationsOf(context)
              ? Duration.zero
              : const Duration(milliseconds: 160),
          child: IgnorePointer(
            ignoring: !active,
            child: ExcludeSemantics(
              excluding: !active,
              child: TickerMode(
                enabled: active,
                child: ActivePage(isActive: active, child: child),
              ),
            ),
          ),
        );
      },
    );
  }
}
