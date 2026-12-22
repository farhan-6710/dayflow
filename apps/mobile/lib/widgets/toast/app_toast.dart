import 'package:material_ui/material_ui.dart';

import 'package:dayflow/widgets/toast_card.dart';
import 'package:dayflow/widgets/toast_host.dart';

export 'package:dayflow/widgets/toast_card.dart' show ToastKind;

/// What the toast says.
typedef ToastContent = ({ToastKind kind, String title, String? description});

/// The one toast, at the top in the middle. A new one takes its place; a
/// loading one changes into how it went.
abstract final class Toast {
  static final content = ValueNotifier<ToastContent?>(null);
  static OverlayEntry? _entry;
  static OverlayState? _overlay;

  /// Counts the toasts, so an old save can't change a newer toast.
  static int turn = 0;

  static int show(OverlayState overlay, ToastContent next) {
    _overlay = overlay;
    // A fresh entry stays above a sheet or page opened since the last one
    _remove();
    _entry = OverlayEntry(builder: (_) => ToastHost(onGone: _remove));
    overlay.insert(_entry!);
    content.value = next;
    return ++turn;
  }

  static void change(int of, ToastContent next) {
    if (of != turn) return;
    if (_entry == null && _overlay?.mounted == true) {
      show(_overlay!, next);
      return;
    }
    content.value = next;
  }

  /// An entry of a closed screen is only forgotten.
  static void _remove() {
    if (_entry?.mounted ?? false) _entry!.remove();
    _entry = null;
  }
}

/// A loading toast, which [done] or [failed] then change.
class ToastHandle {
  ToastHandle._(this._turn);

  final int _turn;

  void done(String title, {String? description}) => Toast.change(_turn, (
    kind: ToastKind.done,
    title: title,
    description: description,
  ));

  /// Shown even when a newer toast is up: a failure must not go unseen.
  void failed(String why) {
    Toast.turn = _turn;
    Toast.change(_turn, (
      kind: ToastKind.failed,
      title: 'Something went wrong',
      description: why,
    ));
  }
}

/// A short message.
void showAppToast(BuildContext context, String message) => toastOn(
  Overlay.of(context, rootOverlay: true),
  (kind: ToastKind.info, title: message, description: null),
);

/// [showAppToast] for after an `await`, when the widget may be gone.
void toastOn(OverlayState overlay, ToastContent content) =>
    Toast.show(overlay, content);

/// A toast with a spinner, for as long as something saves.
ToastHandle showLoadingToast(
  BuildContext context,
  String title, {
  String? description,
}) => ToastHandle._(
  Toast.show(Overlay.of(context, rootOverlay: true), (
    kind: ToastKind.loading,
    title: title,
    description: description,
  )),
);
