import 'package:dayflow/data/query.dart';
import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/widgets/error_banner.dart';
import 'package:material_ui/material_ui.dart';

/// What every screen shows for its [queries]: a spinner while they load, why
/// they failed with "Try again", and then the content. It rebuilds when their
/// data changes. Inside [builder] the `data` of each query is never null.
class LoadView extends StatelessWidget {
  const LoadView({super.key, required this.queries, required this.builder});

  final List<Query<Object?>> queries;
  final WidgetBuilder builder;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge(queries),
      builder: (context, _) {
        final failed = queries.where((query) => query.error != null).toList();
        final isLoaded = queries.every((query) => query.data != null);
        if (!isLoaded && failed.isEmpty) {
          return const Padding(
            padding: EdgeInsets.all(AppSpace.xxl),
            child: Center(child: CircularProgressIndicator()),
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Always a widget here, so the content below keeps its place and
            // with it what was typed
            failed.isEmpty
                ? const SizedBox.shrink()
                : ErrorBanner(
                    message: failed.first.error!,
                    onRetry: () {
                      for (final query in failed) {
                        query.load();
                      }
                    },
                  ),
            if (isLoaded) builder(context),
          ],
        );
      },
    );
  }
}
