import 'package:material_ui/material_ui.dart';

import 'package:dayflow/data/query.dart';
import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/theme/app_palette.dart';
import 'package:dayflow/theme/app_text_styles.dart';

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
            failed.isEmpty
                ? const SizedBox.shrink()
                : _ErrorBanner(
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

/// Says why data did not load, with a "Try again" button.
class _ErrorBanner extends StatelessWidget {
  const _ErrorBanner({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Container(
      margin: const EdgeInsets.only(bottom: AppSpace.md),
      padding: const EdgeInsets.all(AppSpace.md),
      decoration: BoxDecoration(
        color: palette.destructive.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(AppRadius.control),
        border: Border.all(color: palette.destructive.withValues(alpha: 0.4)),
      ),
      child: Row(
        spacing: AppSpace.sm,
        children: [
          Icon(Icons.error_outline_rounded, color: palette.destructive),
          Expanded(
            child: Text(
              message,
              style: AppTextStyles.label.copyWith(color: palette.foreground),
            ),
          ),
          OutlinedButton(onPressed: onRetry, child: const Text('Try again')),
        ],
      ),
    );
  }
}
