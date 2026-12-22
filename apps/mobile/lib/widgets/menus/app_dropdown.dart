import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/widgets/menus/app_dropdown_panel.dart';
import 'package:dayflow/widgets/menus/dropdown_layout.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// Opens [rows] (`DropdownRow`s) beside the widget of [context], and returns
/// the value of the chosen one. Null when it was closed with a tap outside or
/// the back button. Every menu and dropdown of the app opens with this.
Future<T?> showAppDropdown<T>(
  BuildContext context, {
  required List<Widget> rows,
  bool matchWidth = false,
}) {
  HapticFeedback.selectionClick();
  // The keyboard would come back once the menu closes
  FocusManager.instance.primaryFocus?.unfocus();
  final isStill = MediaQuery.disableAnimationsOf(context);
  final anchor = context.findRenderObject()! as RenderBox;
  return showGeneralDialog<T>(
    context: context,
    useRootNavigator: false,
    barrierDismissible: true,
    barrierLabel: 'Close',
    barrierColor: Colors.transparent,
    transitionDuration: Duration(milliseconds: isStill ? 0 : 160),
    transitionBuilder: (_, _, _, child) => child,
    pageBuilder: (_, animation, _) => _Dropdown(
      anchor: anchor,
      animation: animation,
      matchWidth: matchWidth,
      rows: rows,
    ),
  );
}

/// Keeps the panel beside its button, also while the keyboard closes or the
/// phone turns. It fades in and grows out of the corner next to the button.
class _Dropdown extends StatefulWidget {
  const _Dropdown({
    required this.anchor,
    required this.animation,
    required this.matchWidth,
    required this.rows,
  });

  final RenderBox anchor;
  final Animation<double> animation;

  /// As wide as the button, for the fields of a form.
  final bool matchWidth;
  final List<Widget> rows;

  @override
  State<_Dropdown> createState() => _DropdownState();
}

class _DropdownState extends State<_Dropdown> {
  /// With less room than this below the button, it opens upwards.
  static const _enoughRoom = 280.0;
  late Rect _button = _measure();
  late final _curve = CurvedAnimation(
    parent: widget.animation,
    curve: Curves.easeOutCubic,
  );

  Rect _measure() =>
      widget.anchor.localToGlobal(Offset.zero) & widget.anchor.size;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // The screen changed, so look again where the button is after the layout
    MediaQuery.of(context);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && widget.anchor.attached) {
        setState(() => _button = _measure());
      }
    });
  }

  @override
  void dispose() {
    _curve.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final screen = media.viewPadding.deflateRect(Offset.zero & media.size);
    final below = screen.bottom - _button.bottom;
    final above = _button.top - screen.top;
    final opensUp = below < _enoughRoom && above > below;
    final isRight = _button.center.dx > screen.center.dx;
    return CustomSingleChildLayout(
      delegate: DropdownLayout(
        button: _button,
        screen: screen.deflate(AppSpace.sm),
        opensUp: opensUp,
        isRight: isRight,
        matchWidth: widget.matchWidth,
      ),
      child: FadeTransition(
        opacity: _curve,
        child: ScaleTransition(
          scale: Tween<double>(begin: 0.92, end: 1).animate(_curve),
          alignment: Alignment(isRight ? 1 : -1, opensUp ? 1 : -1),
          child: AppDropdownPanel(rows: widget.rows),
        ),
      ),
    );
  }
}
