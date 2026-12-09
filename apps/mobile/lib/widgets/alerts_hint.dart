import 'package:material_ui/material_ui.dart';

import 'package:dayflow/data/app_data.dart';
import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/theme/app_palette.dart';
import 'package:dayflow/theme/app_text_styles.dart';
import 'package:dayflow/widgets/app_card.dart';

/// Shown only while Android blocks exact alerts ("Alarms & reminders" is
/// off): alerts still fire, maybe a few minutes late. The button opens the
/// system setting; the hint checks again when the app comes back.
class OnTimeHint extends StatefulWidget {
  const OnTimeHint({super.key});

  @override
  State<OnTimeHint> createState() => _OnTimeHintState();
}

class _OnTimeHintState extends State<OnTimeHint> {
  bool _onTime = true;
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onResume: _check);
    WidgetsBinding.instance.addPostFrameCallback((_) => _check());
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  Future<void> _check() async {
    final onTime = await AppDataScope.of(context).reminders.canAlertOnTime();
    if (mounted) setState(() => _onTime = onTime);
  }

  @override
  Widget build(BuildContext context) {
    if (_onTime) return const SizedBox.shrink();
    final palette = context.palette;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpace.md),
      child: AppCard(
        padding: const EdgeInsets.all(AppSpace.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: AppSpace.sm,
          children: [
            Text(
              'Alerts may arrive a few minutes late. Allow alarms and '
              'reminders so they fire on the minute.',
              style: AppTextStyles.label.copyWith(color: palette.foreground),
            ),
            OutlinedButton(
              onPressed: AppDataScope.of(context).reminders.askToAlertOnTime,
              child: const Text('Allow on-time alerts'),
            ),
          ],
        ),
      ),
    );
  }
}
