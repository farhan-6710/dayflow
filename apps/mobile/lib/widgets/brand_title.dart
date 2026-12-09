import 'package:material_ui/material_ui.dart';

import 'package:dayflow/constants/app_assets.dart';
import 'package:dayflow/constants/brand_manifest.dart';
import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/theme/app_palette.dart';
import 'package:dayflow/theme/app_text_styles.dart';

/// The logo mark beside the brand name, as in the drawer and on sign in.
class BrandTitle extends StatelessWidget {
  const BrandTitle({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      spacing: AppSpace.sm,
      children: [
        Image.asset(
          AppAssets.logoFor(Theme.of(context).brightness),
          width: 36,
          height: 36,
        ),
        Text(
          BrandManifest.name,
          style: AppTextStyles.pageTitle.copyWith(
            color: context.palette.foreground,
          ),
        ),
      ],
    );
  }
}
