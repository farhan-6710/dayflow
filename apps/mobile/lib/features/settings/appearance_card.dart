import 'package:dayflow/constants/brand_manifest.dart';
import 'package:dayflow/data/app_data_scope.dart';
import 'package:dayflow/features/settings/theme_choice_field.dart';
import 'package:dayflow/services/profile_service.dart';
import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/theme/app_palette.dart';
import 'package:dayflow/theme/app_text_styles.dart';
import 'package:dayflow/widgets/cards/section_card.dart';
import 'package:dayflow/widgets/load_view.dart';
import 'package:dayflow/widgets/toast/save_with_toast.dart';
import 'package:material_ui/material_ui.dart';

/// The theme, which stays on this phone, and page transitions, which are saved
/// to the account.
class AppearanceCard extends StatelessWidget {
  const AppearanceCard({super.key});

  /// Shows the change at once. The load afterwards takes it back if the save
  /// failed.
  Future<void> _savePageTransitions(BuildContext context, bool isOn) async {
    final pageTransitions = AppDataScope.of(context).pageTransitions;
    pageTransitions.setData(isOn);
    await saveWithToast(
      context,
      () => updatePageTransitions(isOn),
      done: 'Saved',
    );
    await pageTransitions.load();
  }

  @override
  Widget build(BuildContext context) {
    final data = AppDataScope.of(context);
    return SectionCard(
      title: 'Appearance',
      summary: 'How ${BrandManifest.name} looks on this phone',
      bodyPadding: SectionCard.formPadding,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: AppSpace.md,
          children: [
            const ThemeChoiceField(),
            LoadView(
              queries: [data.pageTransitions],
              builder: (context) => _PreferenceToggle(
                label: 'Page transitions',
                description: 'Fade between tabs.',
                value: data.pageTransitions.data!,
                onChanged: (isOn) => _savePageTransitions(context, isOn),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// A labelled switch with a short description.
class _PreferenceToggle extends StatelessWidget {
  const _PreferenceToggle({
    required this.label,
    required this.description,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final String description;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return SwitchListTile(
      value: value,
      onChanged: onChanged,
      contentPadding: EdgeInsets.zero,
      visualDensity: const VisualDensity(vertical: -3),
      title: Text(
        label,
        style: AppTextStyles.body.copyWith(color: palette.foreground),
      ),
      subtitle: Text(
        description,
        style: AppTextStyles.bodySmall.copyWith(color: palette.mutedForeground),
      ),
    );
  }
}
