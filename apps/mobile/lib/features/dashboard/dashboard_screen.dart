import 'package:dayflow/app/app_tab.dart';
import 'package:dayflow/data/app_data_scope.dart';
import 'package:dayflow/features/assistant/assistant_button.dart';
import 'package:dayflow/features/dashboard/home_banner.dart';
import 'package:dayflow/features/dashboard/home_cards.dart';
import 'package:dayflow/widgets/page/page_scaffold.dart';
import 'package:material_ui/material_ui.dart';

/// Home: a banner with the day at a glance, then a card for each thing to act
/// on.
class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key, required this.onOpenTab});

  final ValueChanged<AppTab> onOpenTab;

  @override
  Widget build(BuildContext context) {
    return PageScaffold(
      onRefresh: AppDataScope.of(context).loadAll,
      banner: const HomeBanner(),
      actions: const [AssistantButton()],
      children: [HomeCards(onOpenTab: onOpenTab)],
    );
  }
}
