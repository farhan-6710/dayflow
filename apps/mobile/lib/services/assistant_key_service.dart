import 'package:dayflow/models/assistant_key.dart';
import 'package:dayflow/services/api_client.dart';

/// Get whether a Gemini API key is saved, and how it ends.
Future<AssistantKey> getAssistantKey() async =>
    AssistantKey.fromJson(await api.get('/profile/assistant-key'));

/// Save the key, or replace it.
Future<void> updateAssistantKey(String key) =>
    api.put('/profile/assistant-key', {'assistant_key': key});

/// Remove the key.
Future<void> deleteAssistantKey() => api.delete('/profile/assistant-key');
