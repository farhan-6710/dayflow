import 'package:material_ui/material_ui.dart';

import 'package:dayflow/app/app_bottom_nav.dart';
import 'package:dayflow/app/app_drawer.dart';
import 'package:dayflow/app/fading_page.dart';
import 'package:dayflow/app/nav_destination.dart';

/// A signed-in portal: drawer, bottom bar and one page per destination.
///
/// Navigation is one selected destination rather than a router: every page
/// stays mounted (stacked and faded), so each keeps its filters, search text
/// and selected day when the user switches away and back. Detail and account
/// pages open on top through named routes.
class TabShell<T extends NavDestination> extends StatelessWidget {
  const TabShell({
    super.key,
    required this.tab,
    required this.destinations,
    required this.tabs,
    required this.pageFor,
    required this.onSignOut,
  });

  /// The selected destination, owned by the app so pages on top can switch it.
  final ValueNotifier<T> tab;

  /// Every destination, in drawer order.
  final List<T> destinations;

  /// The destinations with a bottom-bar tab.
  final List<T> tabs;
  final Widget Function(T destination) pageFor;
  final VoidCallback onSignOut;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: tab,
      builder: (context, current, _) => Scaffold(
        drawer: AppDrawer<T>(
          destinations: destinations,
          current: current,
          onSignOut: onSignOut,
          onSelect: (destination) {
            Navigator.of(context).pop(); // Close the drawer first.
            tab.value = destination;
          },
        ),
        body: Stack(
          children: [
            for (final destination in destinations)
              FadingPage(
                active: destination == current,
                child: pageFor(destination),
              ),
          ],
        ),
        bottomNavigationBar: AppBottomNav<T>(
          tabs: tabs,
          current: current,
          onSelect: (destination) => tab.value = destination,
        ),
      ),
    );
  }
}
