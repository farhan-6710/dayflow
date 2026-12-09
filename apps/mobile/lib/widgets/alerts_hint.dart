import 'package:material_ui/material_ui.dart';

import 'package:dayflow/data/app_data.dart';
import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/theme/app_palette.dart';
import 'package:dayflow/theme/app_text_styles.dart';
import 'package:dayflow/widgets/app_card.dart';

/// Says why reminder alerts may not show (on Home and Daily Reminders), and checks again when the app
/// comes back: notifications off (no alert at all; only Settings can turn
/// them back on), or exact alarms off (Android may then delay alerts by up to an hour;
/// the button opens that setting). Hidden when both are fine.
class AlertsHint extends StatefulWidget {
  const AlertsHint({super.key});

  @override
  State<AlertsHint> createState() => _AlertsHintState();
}

class _AlertsHintState extends State<AlertsHint> {
  bool _canNotify = true;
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
    final reminders = AppDataScope.of(context).reminders;
    final canNotify = await reminders.canNotify();
    final onTime = await reminders.canAlertOnTime();
    if (!mounted) return;
    setState(() {
      _canNotify = canNotify;
      _onTime = onTime;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_canNotify && _onTime) return const SizedBox.shrink();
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
              _canNotify
                  ? 'Reminders can alert late, sometimes by up to an hour. '
                        'Allow alarms and reminders so they fire on the minute.'
                  : 'Notifications are off for DayFlow, so reminders can\'t '
                        'alert you. Turn them on in Settings, Apps, DayFlow, '
                        'Notifications.',
              style: AppTextStyles.label.copyWith(color: palette.foreground),
            ),
            if (_canNotify)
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
