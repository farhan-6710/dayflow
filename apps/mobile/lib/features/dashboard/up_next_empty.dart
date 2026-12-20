import 'package:material_ui/material_ui.dart';

import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/theme/app_palette.dart';
import 'package:dayflow/theme/app_text_styles.dart';
import 'package:dayflow/widgets/app_card.dart';

/// The card when nothing is left for today, or nothing has loaded yet.
class UpNextEmpty extends StatelessWidget {
  const UpNextEmpty(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return AppCard(
      padding: const EdgeInsets.all(AppSpace.md),
      child: SizedBox(
        width: double.infinity,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Up next today',
              style: AppTextStyles.caption.copyWith(color: palette.brandText),
            ),
            Text(
              text,
              style: AppTextStyles.cardTitle.copyWith(
                color: palette.foreground,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
