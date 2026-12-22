import 'package:dayflow/constants/app_assets.dart';
import 'package:dayflow/theme/app_palette.dart';
import 'package:dayflow/theme/surfaces.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

/// Behind the chat with Flowy, as on web (`AssistantBackground`): the day's dial
/// rising over soft hills, with a thread flowing through it like Flowy's mark.
class AssistantBackground extends StatelessWidget {
  const AssistantBackground({super.key});

  /// As tall as on web, at the bottom of the screen.
  static const double _height = 420;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    Widget drawing(String asset, Color color) => SvgPicture.asset(
      asset,
      fit: BoxFit.cover,
      alignment: Alignment.bottomCenter,
      colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
      excludeFromSemantics: true,
    );
    // Orange to amber, like `bg-brand-gradient` on web
    Widget inGradient(Widget child) => ShaderMask(
      blendMode: BlendMode.srcIn,
      shaderCallback: brandGradient.createShader,
      child: child,
    );
    return IgnorePointer(
      child: Align(
        alignment: Alignment.bottomCenter,
        child: SizedBox(
          height: _height,
          width: double.infinity,
          child: Stack(
            fit: StackFit.expand,
            children: [
              Opacity(
                opacity: 0.45,
                child: inGradient(
                  drawing(AppAssets.assistantDial, palette.brand),
                ),
              ),
              drawing(AppAssets.assistantHills, palette.foreground),
              Opacity(
                opacity: 0.8,
                child: inGradient(
                  drawing(AppAssets.assistantThread, palette.brand),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
