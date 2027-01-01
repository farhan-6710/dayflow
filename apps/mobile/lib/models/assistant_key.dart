/// The user's own Gemini API key, as the app may know it. The key itself stays
/// on the server.
class AssistantKey {
  const AssistantKey({required this.isSaved, this.lastFour});

  factory AssistantKey.fromJson(Map<String, dynamic> json) => AssistantKey(
    isSaved: json['is_saved'] as bool,
    lastFour: json['last_four'] as String?,
  );

  final bool isSaved;

  /// Its last 4 characters. Null without a key, or when the server can't read
  /// the saved one.
  final String? lastFour;
}
