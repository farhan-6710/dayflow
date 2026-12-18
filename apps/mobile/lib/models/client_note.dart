import 'package:dayflow/models/has_id.dart';

/// A private note about a client. Only the freelancer sees it.
class ClientNote implements HasId {
  const ClientNote({
    required this.id,
    required this.clientId,
    required this.body,
    required this.writtenAt,
    this.isEdited = false,
  });

  @override
  final String id;
  final String clientId;
  final String body;
  final DateTime writtenAt;
  final bool isEdited;
}
