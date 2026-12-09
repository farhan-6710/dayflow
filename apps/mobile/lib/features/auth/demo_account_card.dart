import 'package:material_ui/material_ui.dart';

import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/constants/demo_account.dart';
import 'package:dayflow/theme/app_text_styles.dart';
import 'package:dayflow/theme/app_palette.dart';
import 'package:dayflow/widgets/app_card.dart';

/// The public demo credentials, for display only. They are never submitted or checked.
class DemoAccountCard extends StatelessWidget {
  const DemoAccountCard({super.key, required this.onDismiss});

  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return AppCard(
      padding: const EdgeInsets.fromLTRB(
        AppSpace.lg,
        AppSpace.xs,
        AppSpace.xs,
        AppSpace.md,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Just looking around?',
                  style: AppTextStyles.cardTitle.copyWith(
                    fontSize: 17,
                    color: palette.success,
                  ),
                ),
              ),
              IconButton(
                tooltip: 'Dismiss',
                onPressed: onDismiss,
                icon: Icon(
                  Icons.close_rounded,
                  size: 20,
                  color: palette.mutedForeground,
                ),
              ),
            ],
          ),
          _Credential(label: 'Email', value: DemoAccount.email),
          _Credential(label: 'Password', value: DemoAccount.password),
        ],
      ),
    );
  }
}

class _Credential extends StatelessWidget {
  const _Credential({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Row(
      children: [
        SizedBox(
          width: 76,
          child: Text(
            label,
            style: AppTextStyles.label.copyWith(color: palette.mutedForeground),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: AppTextStyles.label.copyWith(color: palette.chartAccent),
          ),
        ),
      ],
    );
  }
}
