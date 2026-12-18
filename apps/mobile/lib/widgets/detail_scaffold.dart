import 'package:material_ui/material_ui.dart';

import 'package:dayflow/widgets/page_scaffold.dart';

/// A page opened on top of the app (a detail or account page): its own
/// Scaffold, a back arrow, the title and actions, then the content.
class DetailScaffold extends StatelessWidget {
  const DetailScaffold({
    super.key,
    required this.title,
    this.actions = const [],
    this.onRefresh,
    required this.children,
  });

  final String title;
  final List<Widget> actions;

  /// Pull down to reload.
  final RefreshCallback? onRefresh;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: PageScaffold(
        showBack: true,
        title: title,
        actions: actions,
        onRefresh: onRefresh,
        children: children,
      ),
    );
  }
}
