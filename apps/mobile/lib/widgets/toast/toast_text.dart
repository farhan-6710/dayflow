import 'package:dayflow/theme/app_palette.dart';
import 'package:dayflow/theme/app_text_styles.dart';
import 'package:dayflow/widgets/toast/toast_card.dart';
import 'package:material_ui/material_ui.dart';

/// The words of a toast: its title, and a line under it when there is one.
class ToastText extends StatelessWidget {
  const ToastText({super.key, required this.content});

  final ToastContent content;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final description = content.description ?? '';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          content.title,
          style: AppTextStyles.label.copyWith(color: palette.foreground),
        ),
        if (description.isNotEmpty)
          Text(
            description,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.bodySmall.copyWith(
              color: palette.mutedForeground,
            ),
          ),
      ],
    );
  }
}
