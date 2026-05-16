class TaskModel {
  TaskModel({
    required this.id,
    required this.projectId,
    required this.title,
    required this.assignedTo,
    required this.category,
    required this.status,
    this.evidenceUrl,
    this.createdAt,
  });

  final int id;
  final String projectId;
  final String title;
  final String assignedTo;
  final String category;
  final String status;
  final String? evidenceUrl;
  final DateTime? createdAt;

  bool get isDone => status.toLowerCase() == 'done';

  factory TaskModel.fromJson(Map<String, dynamic> json) {
    return TaskModel(
      id: (json['id'] as num).toInt(),
      projectId: (json['project_id'] ?? '').toString(),
      title: (json['title'] ?? '').toString(),
      assignedTo: (json['assigned_to'] ?? '').toString(),
      category: (json['category'] ?? '').toString(),
      status: (json['status'] ?? 'pending').toString(),
      evidenceUrl: json['evidence_url']?.toString(),
      createdAt: json['created_at'] == null
          ? null
          : DateTime.tryParse(json['created_at'].toString()),
    );
  }
}
