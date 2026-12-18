import 'package:material_ui/material_ui.dart';

import 'package:dayflow/data/server_list.dart';
import 'package:dayflow/models/has_id.dart';
import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/theme/app_palette.dart';
import 'package:dayflow/theme/app_text_styles.dart';

/// Says that a list did not load, above what it last held. Takes no space
/// while all is well.
class LoadError extends StatelessWidget {
  const LoadError({super.key, required this.list});

  final ServerList<HasId> list;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return ValueListenableBuilder(
      valueListenable: list.error,
      builder: (context, error, _) => error == null
          ? const SizedBox.shrink()
          : Padding(
              padding: const EdgeInsets.only(bottom: AppSpace.md),
              child: Row(
                spacing: AppSpace.sm,
                children: [
                  Icon(Icons.cloud_off_outlined, color: palette.destructive),
                  Expanded(
                    child: Text(
                      '$error Pull down to try again.',
                      style: AppTextStyles.label.copyWith(
                        color: palette.foreground,
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}
