import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/theme/app_palette.dart';
import 'package:dayflow/theme/app_text_styles.dart';
import 'package:dayflow/theme/surfaces.dart';
import 'package:dayflow/widgets/toast/toast_mark.dart';
import 'package:material_ui/material_ui.dart';

/// What a toast is about: something saving, done, failed, or a plain note.
enum ToastKind { loading, done, failed, info }

/// What the toast says.
typedef ToastContent = ({ToastKind kind, String title, String? description});

/// The toast itself: an icon on the left, which turns from a spinner into a
/// tick or a warning, and the title with a line under it.
class ToastCard extends StatelessWidget {
  const ToastCard({super.key, required this.content, this.onTap});

  final ToastContent content;
  final VoidCallback? onTap;

  static const _maxWidth = 440.0;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final description = content.description;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpace.lg,
        AppSpace.sm,
        AppSpace.lg,
        0,
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: _maxWidth),
        // Its own Material: the toast sits above every page, outside theirs
        child: Material(
          type: MaterialType.transparency,
          child: Semantics(
            liveRegion: true,
            child: GestureDetector(
              onTap: onTap,
              child: Container(
                padding: const EdgeInsets.fromLTRB(
                  AppSpace.md,
                  AppSpace.md,
                  AppSpace.lg,
                  AppSpace.md,
                ),
                decoration: BoxDecoration(
                  color: palette.card,
                  borderRadius: BorderRadius.circular(AppRadius.card),
                  border: Border.all(color: palette.border),
                  boxShadow: cardShadow(palette),
                ),
                // Grows or shrinks smoothly when the text changes
                child: AnimatedSize(
                  duration: const Duration(milliseconds: 200),
                  curve: Curves.easeOutCubic,
                  alignment: Alignment.topLeft,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    spacing: AppSpace.md,
                    children: [
                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 220),
                        transitionBuilder: (child, animation) =>
                            ScaleTransition(
                              scale: animation,
                              child: FadeTransition(
                                opacity: animation,
                                child: child,
                              ),
                            ),
                        child: ToastMark(
                          key: ValueKey(content.kind),
                          kind: content.kind,
                        ),
                      ),
                      Flexible(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              content.title,
                              style: AppTextStyles.label.copyWith(
                                color: palette.foreground,
                              ),
                            ),
                            if (description != null && description.isNotEmpty)
                              Text(
                                description,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: AppTextStyles.bodySmall.copyWith(
                                  color: palette.mutedForeground,
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
