class ProjectModel {
  final String id;
  final String name;
  final String description;
  final DateTime? deadline;
  final List<String> members;
  final String createdBy;

  ProjectModel({
    required this.id,
    required this.name,
    required this.description,
    this.deadline,
    required this.members,
    required this.createdBy,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'deadline': deadline?.toIso8601String(),
      'members': members,
      'created_by': createdBy,
    };
  }

  factory ProjectModel.fromJson(Map<String, dynamic> json) {
    return ProjectModel(
      id: json['id'] as String,
      name: json['name'],
      description: json['description'],
      deadline: json['deadline'] == null
          ? null
          : DateTime.tryParse(json['deadline'] as String),
      members: (json['members'] as List<dynamic>? ?? [])
          .map((member) => member.toString())
          .toList(),
      createdBy: (json['created_by'] ?? '').toString(),
    );
  }
}