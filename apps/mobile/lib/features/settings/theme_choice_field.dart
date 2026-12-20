import 'package:material_ui/material_ui.dart';

import 'package:dayflow/services/theme_store.dart';
import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/theme/app_palette.dart';
import 'package:dayflow/theme/app_text_styles.dart';

/// "Theme": System, Light and Dark side by side, and a line on what the
/// chosen one does.
class ThemeChoiceField extends StatelessWidget {
  const ThemeChoiceField({super.key});

  static const _notes = {
    ThemeChoice.system: 'Follows your phone.',
    ThemeChoice.light: 'Always light.',
    ThemeChoice.dark: 'Always dark.',
  };

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return ListenableBuilder(
      listenable: theme,
      builder: (context, _) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppSpace.sm,
        children: [
          Text(
            'Theme',
            style: AppTextStyles.body.copyWith(color: palette.foreground),
          ),
          Row(
            spacing: AppSpace.sm,
            children: [
              for (final choice in ThemeChoice.values)
                Expanded(
                  child: _ChoiceTile(
                    choice: choice,
                    isChosen: choice == theme.choice,
                  ),
                ),
            ],
          ),
          Text(
            _notes[theme.choice]!,
            style: AppTextStyles.bodySmall.copyWith(
              color: palette.mutedForeground,
            ),
          ),
        ],
      ),
    );
  }
}

/// One choice: its icon over its name. The chosen one is filled.
class _ChoiceTile extends StatelessWidget {
  const _ChoiceTile({required this.choice, required this.isChosen});

  final ThemeChoice choice;
  final bool isChosen;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final ink = isChosen ? palette.primaryForeground : palette.foreground;
    return Semantics(
      button: true,
      selected: isChosen,
      label: '${choice.label} theme',
      excludeSemantics: true,
      child: Material(
        color: isChosen ? palette.primary : palette.field,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.control),
          side: BorderSide(color: isChosen ? palette.primary : palette.border),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => theme.choose(choice),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpace.md),
            child: Column(
              spacing: AppSpace.xs,
              children: [
                Icon(choice.icon, size: 20, color: ink),
                Text(
                  choice.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.label.copyWith(color: ink),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
