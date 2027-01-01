import 'package:dayflow/app/workspace_tabs.dart';
import 'package:dayflow/constants/brand_manifest.dart';
import 'package:dayflow/data/app_data_scope.dart';
import 'package:dayflow/features/assistant/assistant_logo.dart';
import 'package:dayflow/features/assistant/assistant_screen.dart';
import 'package:dayflow/theme/app_motion.dart';
import 'package:dayflow/theme/app_palette.dart';
import 'package:material_ui/material_ui.dart';

/// Opens the chat with Flowy over the page. It rises a little and fades in.
void openAssistant(BuildContext context) {
  final tabs = WorkspaceTabs.of(context)!;
  final isStill = MediaQuery.disableAnimationsOf(context);
  Navigator.of(context).push(
    PageRouteBuilder<void>(
      transitionDuration: Duration(milliseconds: isStill ? 0 : 320),
      reverseTransitionDuration: Duration(milliseconds: isStill ? 0 : 220),
      pageBuilder: (_, _, _) =>
          AssistantScreen(page: tabs.current, openTab: tabs.open),
      transitionsBuilder: (context, animation, _, child) {
        final eased = CurvedAnimation(
          parent: animation,
          curve: AppMotion.slideCurve,
          reverseCurve: Curves.easeInCubic,
        );
        return FadeTransition(
          opacity: eased,
          child: SlideTransition(
            position: Tween(
              begin: const Offset(0, 0.06),
              end: Offset.zero,
            ).animate(eased),
            child: child,
          ),
        );
      },
    ),
  );
}

/// Flowy in the top bar of the workspace's pages. Its arc turns while it is
/// still answering, even with the chat closed.
class AssistantButton extends StatelessWidget {
  const AssistantButton({super.key});

  @override
  Widget build(BuildContext context) {
    final chat = AppDataScope.of(context).assistant;
    return ListenableBuilder(
      listenable: chat,
      builder: (context, _) => IconButton(
        tooltip: 'Ask ${BrandManifest.assistantName}',
        onPressed: () => openAssistant(context),
        icon: AssistantLogo(
          size: 25,
          color: context.palette.brandText,
          isActive: chat.isAnswering,
        ),
      ),
    );
  }
}
