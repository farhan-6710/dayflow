import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import 'package:dayflow/theme/app_palette.dart';

/// A faint drawing of what a card is about, at the right of its heading. It
/// fades out downwards, so it never runs into the rows.
class CardArt extends StatelessWidget {
  const CardArt(this.art, {super.key});

  /// From `AppAssets`.
  final String art;

  @override
  Widget build(BuildContext context) => ShaderMask(
    blendMode: BlendMode.dstIn,
    shaderCallback: (bounds) => const LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [Colors.black, Colors.black, Colors.transparent],
      stops: [0, 0.5, 1],
    ).createShader(bounds),
    child: SvgPicture.asset(
      art,
      fit: BoxFit.cover,
      alignment: Alignment.centerRight,
      colorFilter: ColorFilter.mode(
        context.palette.foreground,
        BlendMode.srcIn,
      ),
      excludeFromSemantics: true,
    ),
  );
}
