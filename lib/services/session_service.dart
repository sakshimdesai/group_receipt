import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

class ProjectSession {
  const ProjectSession({
    required this.projectId,
    required this.projectName,
    required this.members,
    required this.memberName,
  });

  final String projectId;
  final String projectName;
  final List<String> members;
  final String memberName;
}

class SessionService {
  SessionService._();

  static const String _projectIdKey = 'projectId';
  static const String _projectNameKey = 'projectName';
  static const String _memberNameKey = 'memberName';
  static const String _projectMembersKey = 'projectMembers';

  static Future<void> saveProjectSession({
    required String projectId,
    required String projectName,
    required List<String> members,
    String memberName = 'Admin',
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_projectIdKey, projectId);
    await prefs.setString(_projectNameKey, projectName);
    await prefs.setString(_memberNameKey, memberName);
    await prefs.setString(_projectMembersKey, jsonEncode(members));
  }

  static Future<ProjectSession?> loadProjectSession() async {
    final prefs = await SharedPreferences.getInstance();
    final projectId = prefs.getString(_projectIdKey);
    if (projectId == null || projectId.isEmpty) return null;

    final membersJson = prefs.getString(_projectMembersKey);
    List<String> members = [];
    if (membersJson != null && membersJson.isNotEmpty) {
      final decoded = jsonDecode(membersJson);
      if (decoded is List) {
        members = decoded.map((item) => item.toString()).toList();
      }
    }

    return ProjectSession(
      projectId: projectId,
      projectName: prefs.getString(_projectNameKey) ?? '',
      members: members,
      memberName: prefs.getString(_memberNameKey) ?? 'Admin',
    );
  }

  static Future<bool> hasSavedProject() async {
    final session = await loadProjectSession();
    return session != null;
  }
}
