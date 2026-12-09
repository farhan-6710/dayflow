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
      mainAxisSize: MainAxisSize.min,
      spacing: AppSpace.sm,
      children: [
        Image.asset(
          AppAssets.logoFor(Theme.of(context).brightness),
          width: 32,
          height: 32,
          filterQuality: FilterQuality.medium,
          semanticLabel: BrandManifest.name,
        ),
        Flexible(
          child: Text(
            BrandManifest.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.pageTitle.copyWith(
              color: context.palette.foreground,
            ),
          ),
        ),
      ],
    );
  }
}
