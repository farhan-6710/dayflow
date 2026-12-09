import 'package:material_ui/material_ui.dart';

import 'package:dayflow/constants/demo_client.dart';
import 'package:dayflow/data/app_data.dart';
import 'package:dayflow/features/account/account_stats.dart';
import 'package:dayflow/features/account/profile_edit_card.dart';
import 'package:dayflow/features/account/profile_summary_card.dart';
import 'package:dayflow/features/account/quick_links_card.dart';
import 'package:dayflow/models/portal.dart';
import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/widgets/detail_scaffold.dart';
import 'package:dayflow/widgets/metric_grid.dart';

/// Your profile: who you are, a few totals, and shortcuts. Both portals use
/// it; [portal] picks the role label and the totals.
class AccountScreen extends StatelessWidget {
  const AccountScreen({
    super.key,
    required this.portal,
    required this.quickLinks,
  });

  final Portal portal;
  final List<QuickLink> quickLinks;

  @override
  Widget build(BuildContext context) {
    final data = AppDataScope.of(context);
    return ListenableBuilder(
      listenable: Listenable.merge([
        data.account.profile,
        data.tasks.items,
        data.projects,
        data.reminders.items,
        data.activities,
      ]),
      builder: (context, _) => DetailScaffold(
        title: 'Your profile',
        children: [
          ProfileSummaryCard(
            profile: data.account.profile.value,
            roleLabel: portal == Portal.client
                ? 'Client · ${data.clientName(DemoClient.id)}'
                : 'Workspace owner',
          ),
          const SizedBox(height: AppSpace.lg),
          const ProfileEditCard(),
          const SizedBox(height: AppSpace.lg),
          MetricGrid(roundTile: true, items: accountStats(data, portal)),
          const SizedBox(height: AppSpace.lg),
          QuickLinksCard(links: quickLinks),
        ],
      ),
    );
  }
}
