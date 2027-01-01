import 'package:dayflow/features/settings/appearance_card.dart';
import 'package:dayflow/features/settings/assistant_key_card.dart';
import 'package:dayflow/features/settings/delete_account_card.dart';
import 'package:dayflow/features/settings/email_card.dart';
import 'package:dayflow/features/settings/password_card.dart';
import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/widgets/page/page_banner.dart';
import 'package:dayflow/widgets/page/page_scaffold.dart';
import 'package:dayflow/widgets/page/two_columns.dart';
import 'package:material_ui/material_ui.dart';

/// Appearance, the API key for Flowy, email, password and deleting the account.
/// The name is on Profile.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const PageScaffold(
      title: 'Settings',
      banner: PageBanner(
        child: BannerTitle(
          title: 'Settings',
          summary: 'How the app looks, and how you sign in',
        ),
      ),
      children: [
        TwoColumns(
          left: Column(
            spacing: AppSpace.lg,
            children: [AppearanceCard(), AssistantKeyCard(), EmailCard()],
          ),
          right: Column(
            spacing: AppSpace.lg,
            children: [PasswordCard(), DeleteAccountCard()],
          ),
        ),
      ],
    );
  }
}
