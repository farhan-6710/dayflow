import 'package:material_ui/material_ui.dart';

import 'package:dayflow/constants/brand_manifest.dart';
import 'package:dayflow/data/app_data.dart';
import 'package:dayflow/features/settings/settings_card.dart';
import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/models/user_settings.dart';
import 'package:dayflow/widgets/app_toast.dart';
import 'package:dayflow/widgets/save_with_toast.dart';

/// Notifications and Appearance: switches saved to the account, except the
/// theme, which stays on this phone. Nothing reads the notification switches
/// yet, as on web.
class PreferenceCards extends StatelessWidget {
  const PreferenceCards({super.key});

  @override
  Widget build(BuildContext context) {
    final account = AppDataScope.of(context).account;
    final settings = account.settings;
    void save(UserSettings next) => saveWithToast(
      context,
      () => account.saveSettings(next),
      done: 'Saved',
      failed: 'Could not save the setting',
    );

    return ValueListenableBuilder(
      valueListenable: settings,
      builder: (context, value, _) => Column(
        spacing: AppSpace.lg,
        children: [
          SettingsCard(
            title: 'Notifications',
            description: 'Saved to your account.',
            children: [
              PreferenceToggle(
                label: 'In-app reminders',
                description:
                    'Show reminder alerts while you are signed in to ${BrandManifest.name}.',
                value: value.inAppReminders,
                onChanged: (on) => save(value.copyWith(inAppReminders: on)),
              ),
              PreferenceToggle(
                label: 'Email updates',
                description:
                    'Receive task and reminder emails at your account address.',
                value: value.emailUpdates,
                onChanged: (on) => save(value.copyWith(emailUpdates: on)),
              ),
              PreferenceToggle(
                label: 'Push notifications',
                description: 'Allow alerts for due reminders on this phone.',
                value: value.desktopAlerts,
                onChanged: (on) => save(value.copyWith(desktopAlerts: on)),
              ),
              PreferenceToggle(
                label: 'Weekly digest',
                description:
                    'A Monday summary of open tasks and upcoming reminders.',
                value: value.weeklyDigest,
                onChanged: (on) => save(value.copyWith(weeklyDigest: on)),
              ),
            ],
          ),
          SettingsCard(
            title: 'Appearance',
            description: 'The theme follows your device until you choose.',
            children: [
              PreferenceToggle(
                label: 'Dark mode',
                description: 'Use the dark theme in ${BrandManifest.name}.',
                value: value.themeMode == ThemeMode.dark,
                onChanged: (on) {
                  settings.value = value.copyWith(
                    themeMode: on ? ThemeMode.dark : ThemeMode.light,
                  );
                  showAppToast(
                    context,
                    on ? 'Dark theme on' : 'Light theme on',
                  );
                },
              ),
              PreferenceToggle(
                label: 'Page transitions',
                description: 'Fade between tabs.',
                value: value.pageTransitions,
                onChanged: (on) => save(value.copyWith(pageTransitions: on)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
