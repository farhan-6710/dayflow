import 'package:dayflow/models/has_id.dart';

/// A workspace client. Optional details are empty strings when unknown.
class Client implements HasId {
  const Client({
    required this.id,
    required this.company,
    required this.contact,
    required this.email,
    this.mobile = '',
    this.secondaryContact = '',
    this.secondaryNumber = '',
    this.website = '',
    this.isActive = true,
    this.hasPortalAccess = false,
    this.hasSignedIn = false,
  });

  @override
  final String id;
  final String company;
  final String contact;
  final String email;
  final String mobile;
  final String secondaryContact;
  final String secondaryNumber;
  final String website;
  final bool isActive;

  /// Whether the freelancer lets the client into the client portal.
  final bool hasPortalAccess;

  /// Whether the client has signed in to the client portal yet.
  final bool hasSignedIn;
}
