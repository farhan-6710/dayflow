import 'package:material_ui/material_ui.dart';

import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/theme/app_palette.dart';
import 'package:dayflow/theme/app_text_styles.dart';

/// A quiet line in a `SectionCard` that has no rows to show.
class SectionEmpty extends StatelessWidget {
  const SectionEmpty(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(AppSpace.lg),
    child: Text(
      text,
      style: AppTextStyles.label.copyWith(
        color: context.palette.mutedForeground,
      ),
    ),
  );
}
