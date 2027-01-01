import 'package:dayflow/theme/app_palette.dart';
import 'package:dayflow/theme/app_text_styles.dart';
import 'package:material_ui/material_ui.dart';

/// In a card that is off for the demo account: why it is off.
class DemoAccountNote extends StatelessWidget {
  const DemoAccountNote({super.key});

  @override
  Widget build(BuildContext context) => Text(
    'Everyone shares the demo account, so this is off.',
    style: AppTextStyles.bodySmall.copyWith(
      color: context.palette.mutedForeground,
    ),
  );
}
