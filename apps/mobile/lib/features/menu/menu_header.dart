import 'package:dayflow/features/menu/menu_person.dart';
import 'package:dayflow/features/menu/menu_today.dart';
import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/theme/app_palette.dart';
import 'package:dayflow/widgets/app_icon_button.dart';
import 'package:dayflow/widgets/page/banner_waves.dart';
import 'package:material_ui/material_ui.dart';

/// The top of the menu, like the banner of a page: who is signed in, which
/// opens the profile, a button to close the menu, and how today is going.
class MenuHeader extends StatelessWidget {
  const MenuHeader({
    super.key,
    required this.onOpenProfile,
    this.hasToday = true,
  });

  final VoidCallback onOpenProfile;

  /// False in the client portal, which has no tasks of its own.
  final bool hasToday;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: palette.card,
        border: Border(bottom: BorderSide(color: palette.border)),
        borderRadius: const BorderRadius.vertical(
          bottom: Radius.circular(AppRadius.banner),
        ),
      ),
      child: Material(
        type: MaterialType.transparency,
        child: Stack(
          children: [
            const Positioned.fill(child: BannerWaves()),
            SafeArea(
              left: false,
              bottom: false,
              child: Stack(
                children: [
                  Column(
                    children: [
                      MenuPerson(onTap: onOpenProfile),
                      if (hasToday)
                        const Padding(
                          padding: EdgeInsets.fromLTRB(
                            AppSpace.lg,
                            AppSpace.xs,
                            AppSpace.lg,
                            AppSpace.lg,
                          ),
                          child: MenuToday(),
                        ),
                    ],
                  ),
                  Positioned(
                    top: AppSpace.xs,
                    right: AppSpace.xs,
                    child: AppIconButton(
                      icon: Icons.close_rounded,
                      size: 22,
                      label: 'Close menu',
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
