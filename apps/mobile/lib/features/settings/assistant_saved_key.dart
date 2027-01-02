import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/theme/app_palette.dart';
import 'package:dayflow/theme/app_text_styles.dart';
import 'package:material_ui/material_ui.dart';

/// How the saved Gemini API key ends, with Replace and Remove.
class AssistantSavedKey extends StatelessWidget {
  const AssistantSavedKey({
    super.key,
    required this.lastFour,
    required this.isRemoving,
    required this.onReplace,
    required this.onRemove,
  });

  /// Null when the server can't read the saved key.
  final String? lastFour;

  /// Turns both buttons off.
  final bool isRemoving;
  final VoidCallback onReplace;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSpace.md,
      children: [
        Text(
          lastFour == null
              ? "The saved key can't be read. Add it again."
              : 'Your key is saved. It ends in $lastFour.',
          style: AppTextStyles.body.copyWith(color: palette.foreground),
        ),
        Wrap(
          spacing: AppSpace.sm,
          runSpacing: AppSpace.sm,
          children: [
            OutlinedButton(
              onPressed: isRemoving ? null : onReplace,
              child: const Text('Replace'),
            ),
            OutlinedButton(
              onPressed: isRemoving ? null : onRemove,
              style: OutlinedButton.styleFrom(
                foregroundColor: palette.destructive,
              ),
              child: const Text('Remove'),
            ),
          ],
        ),
      ],
    );
  }
}
