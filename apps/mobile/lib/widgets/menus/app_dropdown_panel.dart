import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/theme/app_palette.dart';
import 'package:dayflow/theme/surfaces.dart';
import 'package:material_ui/material_ui.dart';

/// The card of an open dropdown, in the colour of the field that opens it. A
/// long list scrolls inside it.
class AppDropdownPanel extends StatelessWidget {
  const AppDropdownPanel({super.key, required this.rows});

  final List<Widget> rows;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final radius = BorderRadius.circular(AppRadius.card);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: palette.raised,
        borderRadius: radius,
        boxShadow: cardShadow(palette),
      ),
      child: Material(
        color: Colors.transparent,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: BorderSide(color: palette.border),
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(6),
          child: IntrinsicWidth(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: rows,
            ),
          ),
        ),
      ),
    );
  }
}
