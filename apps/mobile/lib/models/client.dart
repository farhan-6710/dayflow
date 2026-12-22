/// A client a project or a task can be for.
class Client {
  const Client({
    required this.id,
    required this.company,
    required this.isActive,
  });

  factory Client.fromJson(Map<String, dynamic> json) => Client(
    id: json['id'] as String,
    company: json['company_name'] as String,
    isActive: json['is_active'] as bool,
  );

  final String id;
  final String company;
  final bool isActive;
}
