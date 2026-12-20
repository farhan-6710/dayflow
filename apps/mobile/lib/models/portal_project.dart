/// A project a freelancer shares with this client.
class PortalProject {
  const PortalProject({
    required this.id,
    required this.name,
    required this.colorHex,
    required this.providerName,
  });

  factory PortalProject.fromJson(Map<String, dynamic> json) => PortalProject(
    id: json['id'] as String,
    name: json['name'] as String,
    colorHex: json['color_hex'] as String,
    providerName: json['provider_name'] as String,
  );

  final String id;
  final String name;
  final String colorHex;

  /// The freelancer.
  final String providerName;
}
