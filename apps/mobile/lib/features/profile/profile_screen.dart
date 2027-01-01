import 'package:dayflow/data/app_data_scope.dart';
import 'package:dayflow/features/assistant/assistant_button.dart';
import 'package:dayflow/features/profile/profile_banner.dart';
import 'package:dayflow/features/profile/profile_edit_card.dart';
import 'package:dayflow/features/profile/profile_links_card.dart';
import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/widgets/load_view.dart';
import 'package:dayflow/widgets/page/page_scaffold.dart';
import 'package:material_ui/material_ui.dart';

/// Who you are, your display name, Settings and Sign out.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key, this.title});

  /// Set when it opens on top of another page, see `PageTopBar`.
  final String? title;

  @override
  Widget build(BuildContext context) {
    final profile = AppDataScope.of(context).profile;
    return PageScaffold(
      title: title,
      onRefresh: profile.load,
      banner: const ProfileBanner(),
      // Flowy belongs to the workspace, whose pages have no title
      actions: [if (title == null) const AssistantButton()],
      children: [
        LoadView(
          queries: [profile],
          // A new name, such as one saved on web, starts the field again
          builder: (context) => ProfileEditCard(
            key: ValueKey(profile.data!.name),
            name: profile.data!.name,
          ),
        ),
        const SizedBox(height: AppSpace.lg),
        const ProfileLinksCard(),
      ],
    );
  }
}
