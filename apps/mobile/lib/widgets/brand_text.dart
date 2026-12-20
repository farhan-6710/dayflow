import 'package:material_ui/material_ui.dart';

import 'package:dayflow/theme/app_palette.dart';

/// A large word or number in the orange gradient: what the page is about now.
class BrandText extends StatelessWidget {
  const BrandText(this.text, {super.key, required this.style});

  final String text;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return ShaderMask(
      blendMode: BlendMode.srcIn,
      shaderCallback: (bounds) =>
          LinearGradient(colors: [palette.brandText, palette.brandTextEnd])
              .createShader(bounds),
      child: Text(text, style: style.copyWith(color: palette.brandText)),
    );
  }
}
