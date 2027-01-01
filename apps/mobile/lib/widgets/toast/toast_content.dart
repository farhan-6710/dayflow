/// What a toast is about: something saving, done, failed, or a plain note.
enum ToastKind { loading, done, failed, info }

/// What the toast says.
typedef ToastContent = ({ToastKind kind, String title, String? description});
