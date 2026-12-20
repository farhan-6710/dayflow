import 'package:material_ui/material_ui.dart';

import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/theme/app_palette.dart';
import 'package:dayflow/theme/app_text_styles.dart';

/// One question to start with, as a pill.
class AssistantSuggestion extends StatelessWidget {
  const AssistantSuggestion(this.label, this.icon, this.onAsk, {super.key});

  /// Questions it answers well, as on web (`assistantSuggestions.js`).
  static const all = [
    ('Show my pending tasks', Icons.check_circle_outline_rounded),
    ('How do I create a new task?', Icons.add_task_rounded),
    ("View today's schedule", Icons.calendar_today_outlined),
    ('Summarize my projects', Icons.folder_outlined),
  ];

  final String label;
  final IconData icon;
  final ValueChanged<String> onAsk;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Material(
      color: palette.card,
      shape: StadiumBorder(side: BorderSide(color: palette.border)),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => onAsk(label),
        child: Padding(
          padding: const EdgeInsets.all(6),
          child: Row(
            spacing: AppSpace.md,
            children: [
              CircleAvatar(
                radius: 16,
                backgroundColor: palette.secondary,
                child: Icon(icon, size: 17, color: palette.foreground),
              ),
              Expanded(
                child: Text(
                  label,
                  style: AppTextStyles.body.copyWith(color: palette.foreground),
                ),
              ),
              Icon(
                Icons.north_east_rounded,
                size: 16,
                color: palette.mutedForeground,
              ),
              const SizedBox(width: AppSpace.xs),
            ],
          ),
        ),
      ),
    );
  }
}
