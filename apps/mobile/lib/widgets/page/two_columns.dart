import 'package:material_ui/material_ui.dart';

import 'package:dayflow/theme/app_dimensions.dart';

/// Two parts of a page: side by side on a wide screen, such as a phone in
/// landscape, and below each other on a narrow one.
class TwoColumns extends StatelessWidget {
  const TwoColumns({super.key, required this.left, required this.right});

  static const double minWidth = 600;

  final Widget left;
  final Widget right;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= minWidth;
        // One Flex for both, so turning the phone keeps what each part holds
        return Flex(
          direction: isWide ? Axis.horizontal : Axis.vertical,
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          spacing: isWide ? AppSpace.xxl : AppSpace.xl,
          children: [
            Flexible(flex: isWide ? 1 : 0, child: left),
            Flexible(flex: isWide ? 1 : 0, child: right),
          ],
        );
      },
    );
  }
}
