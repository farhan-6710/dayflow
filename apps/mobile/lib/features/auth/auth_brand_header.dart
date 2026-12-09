import 'package:material_ui/material_ui.dart';

import 'package:dayflow/constants/app_assets.dart';
import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/theme/app_palette.dart';
import 'package:dayflow/theme/app_text_styles.dart';
import 'package:dayflow/widgets/brand_title.dart';

/// Brand row, illustration and the "Sign in" heading at the top of sign in.
class AuthBrandHeader extends StatelessWidget {
  const AuthBrandHeader({super.key});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Column(
      children: [
        const BrandTitle(),
        Image.asset(
          AppAssets.authFor(Theme.of(context).brightness),
          height: 130,
          excludeFromSemantics: true,
        ),
        const SizedBox(height: AppSpace.sm),
        SizedBox(
          width: double.infinity,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: AppSpace.xs,
            children: [
              Text(
                'Sign in',
                style: AppTextStyles.greeting.copyWith(
                  color: palette.foreground,
                ),
              ),
              Text(
                'Use your email and password to open your workspace.',
                style: AppTextStyles.body.copyWith(
                  color: palette.mutedForeground,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
