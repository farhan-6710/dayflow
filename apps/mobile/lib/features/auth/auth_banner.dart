import 'package:dayflow/constants/app_assets.dart';
import 'package:dayflow/data/portal_store.dart';
import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/widgets/page/brand_title.dart';
import 'package:dayflow/widgets/page/page_banner.dart';
import 'package:dayflow/widgets/tabs/tab_fade_in.dart';
import 'package:material_ui/material_ui.dart';

/// The banner of the sign-in screen: the brand, and the picture of the side that
/// is chosen.
class AuthBanner extends StatelessWidget {
  const AuthBanner({super.key, required this.portal});

  final AppPortal portal;

  @override
  Widget build(BuildContext context) {
    final name = portal == AppPortal.client
        ? 'illo-auth-client'
        : 'illo-auth-workspace';
    // Smaller on a low screen, so the form starts in view
    final height = (MediaQuery.sizeOf(context).height * 0.2).clamp(96.0, 190.0);
    return PageBanner(
      isBelowBar: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppSpace.lg,
        children: [
          const BrandTitle(),
          TabFadeIn(
            tab: portal,
            child: Center(
              child: Image.asset(
                AppAssets.pictureFor(name, Theme.of(context).brightness),
                height: height,
                excludeFromSemantics: true,
                gaplessPlayback: true,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
