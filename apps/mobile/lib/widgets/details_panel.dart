import 'package:material_ui/material_ui.dart';

import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/theme/app_palette.dart';
import 'package:dayflow/theme/app_text_styles.dart';
import 'package:dayflow/widgets/app_card.dart';
import 'package:dayflow/widgets/app_section_header.dart';

/// One labelled value in a [DetailsPanel].
typedef DetailRow = ({IconData icon, String label, String value});

/// A titled card of label and value rows, like the web's `DetailsPanel`
/// (Project Details, Client Details).
class DetailsPanel extends StatelessWidget {
  const DetailsPanel({super.key, required this.title, required this.rows});

  final String title;
  final List<DetailRow> rows;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return AppCard(
      padding: const EdgeInsets.all(AppSpace.lg),
      child: Column(
        children: [
          AppSectionHeader(title: title),
          const SizedBox(height: AppSpace.sm),
          for (final row in rows)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpace.sm),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: AppSpace.md,
                children: [
                  Icon(row.icon, size: 20, color: palette.mutedForeground),
                  Text(
                    row.label,
                    style: AppTextStyles.label.copyWith(
                      color: palette.mutedForeground,
                    ),
                  ),
                  Expanded(
                    child: Text(
                      row.value.isEmpty ? '—' : row.value,
                      textAlign: TextAlign.end,
                      style: AppTextStyles.body.copyWith(
                        color: palette.foreground,
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
