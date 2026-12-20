import 'package:material_ui/material_ui.dart';

import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/theme/app_palette.dart';
import 'package:dayflow/theme/app_text_styles.dart';

/// The title above a form of the sign-in screen, and a line under it.
class AuthHeading extends StatelessWidget {
  const AuthHeading({super.key, required this.title, required this.text});

  final String title;
  final String text;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpace.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppSpace.xs,
        children: [
          Text(
            title,
            style: AppTextStyles.bannerTitle.copyWith(
              color: palette.foreground,
            ),
          ),
          Text(
            text,
            style: AppTextStyles.body.copyWith(color: palette.mutedForeground),
          ),
        ],
      ),
    );
  }
}
