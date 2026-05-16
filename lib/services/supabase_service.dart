import 'dart:math';

import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseService {
  SupabaseService._();

  static final SupabaseClient _client = Supabase.instance.client;

  static const String _projectsTable = 'projects';
  static const String _tasksTable = 'tasks';
  static const String _joinCodeChars = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';

  static String _generateJoinCode({int length = 6}) {
    final random = Random.secure();
    return List.generate(
      length,
      (_) => _joinCodeChars[random.nextInt(_joinCodeChars.length)],
    ).join();
  }

  static Future<String> createUniqueJoinCode({int maxAttempts = 20}) async {
    for (var attempt = 0; attempt < maxAttempts; attempt++) {
      final joinCode = _generateJoinCode();
      final existing = await _client
          .from(_projectsTable)
          .select('id')
          .eq('id', joinCode)
          .maybeSingle();
      if (existing == null) {
        return joinCode;
      }
    }
    throw Exception('Failed to generate a unique join code.');
  }

  static Future<void> saveProject({
    required String id,
    required String name,
    required String description,
    DateTime? deadline,
    required List<String> members,
    required String createdBy,
  }) async {
    await _client.from(_projectsTable).upsert({
      'id': id,
      'name': name,
      'description': description,
      'deadline': deadline?.toIso8601String(),
      'members': members,
      'created_by': createdBy,
    });
  }

  static Future<Map<String, dynamic>?> fetchProjectByJoinCode(
    String joinCode,
  ) async {
    return _client
        .from(_projectsTable)
        .select()
        .eq('id', joinCode)
        .maybeSingle();
  }

  static Future<void> addTask({
    required String projectId,
    required String title,
    required String assignedTo,
    required String category,
    String status = 'pending',
    String? evidenceUrl,
  }) async {
    await _client.from(_tasksTable).insert({
      'project_id': projectId,
      'title': title,
      'assigned_to': assignedTo,
      'category': category,
      'status': status,
      'evidence_url': evidenceUrl,
    });
  }

  static Future<void> addTasks(List<Map<String, dynamic>> tasks) async {
    if (tasks.isEmpty) return;
    await _client.from(_tasksTable).insert(tasks);
  }

  static Future<List<Map<String, dynamic>>> fetchTasksForProject(
    String projectId,
  ) async {
    final response = await _client
        .from(_tasksTable)
        .select()
        .eq('project_id', projectId)
        .order('created_at', ascending: false);
    return List<Map<String, dynamic>>.from(response);
  }

  static Future<void> markTaskAsDone({
    required int taskId,
    String? evidenceUrl,
  }) async {
    final payload = <String, dynamic>{'status': 'done'};
    if (evidenceUrl != null) {
      payload['evidence_url'] = evidenceUrl;
    }
    await _client.from(_tasksTable).update(payload).eq('id', taskId);
  }

  static Future<void> storeEvidenceUrl({
    required int taskId,
    required String evidenceUrl,
  }) async {
    await _client
        .from(_tasksTable)
        .update({'evidence_url': evidenceUrl}).eq('id', taskId);
  }
}
