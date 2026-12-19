import 'package:material_ui/material_ui.dart';

import 'package:dayflow/constants/app_assets.dart';
import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/widgets/brand_title.dart';
import 'package:dayflow/widgets/page_banner.dart';

/// The banner of Sign in: the brand, what to do, and the illustration.
class AuthBrandHeader extends StatelessWidget {
  const AuthBrandHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return PageBanner(
      isBelowBar: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppSpace.md,
        children: [
          const BrandTitle(),
          BannerTitle(
            title: 'Sign in',
            summary: 'Your tasks, projects and reminders are waiting.',
            trailing: Image.asset(
              AppAssets.auth,
              height: 96,
              excludeFromSemantics: true,
            ),
          ),
        ],
      ),
    );
  }
}
