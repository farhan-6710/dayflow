import 'package:material_ui/material_ui.dart';

import 'package:dayflow/data/app_data.dart';
import 'package:dayflow/features/profile/profile_edit_card.dart';
import 'package:dayflow/features/profile/profile_links_card.dart';
import 'package:dayflow/features/profile/profile_summary.dart';
import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/widgets/load_view.dart';
import 'package:dayflow/widgets/page_scaffold.dart';

/// Who you are, your display name, Settings and Sign out.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final profile = AppDataScope.of(context).profile;
    return PageScaffold(
      onRefresh: profile.load,
      children: [
        LoadView(
          queries: [profile],
          builder: (context) => Column(
            spacing: AppSpace.lg,
            children: [
              ProfileSummary(profile: profile.data!),
              // A new name, such as one saved on web, starts the field again
              ProfileEditCard(
                key: ValueKey(profile.data!.name),
                name: profile.data!.name,
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpace.lg),
        const ProfileLinksCard(),
      ],
    );
  }
}
