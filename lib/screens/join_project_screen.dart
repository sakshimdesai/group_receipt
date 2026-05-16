import 'dart:convert';

import 'package:flutter/material.dart';
import '../services/session_service.dart';
import '../services/supabase_service.dart';
import 'live_board_screen.dart';

class JoinProjectScreen extends StatefulWidget {
  const JoinProjectScreen({super.key});

  @override
  State<JoinProjectScreen> createState() => _JoinProjectScreenState();
}

class _JoinProjectScreenState extends State<JoinProjectScreen> {
  final TextEditingController _joinCodeController = TextEditingController();

  bool _isLoading = false;
  Map<String, dynamic>? _project;
  String? _selectedMember;

  @override
  void dispose() {
    _joinCodeController.dispose();
    super.dispose();
  }

  Future<void> _fetchProject() async {
    final rawCode = _joinCodeController.text.trim();
    if (rawCode.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter a join code first.')),
      );
      return;
    }

    setState(() {
      _isLoading = true;
      _selectedMember = null;
      _project = null;
    });

    try {
      final project = await SupabaseService.fetchProjectByJoinCode(
        rawCode.toUpperCase(),
      );
      if (!mounted) return;

      if (project == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Project not found.')),
        );
      } else {
        setState(() {
          _project = project;
        });
        if (_parseMembers(project['members']).isEmpty) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'This project has no members yet — ask the admin to add members first.',
              ),
            ),
          );
        }
      }
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to fetch project: $error')),
      );
    } finally {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _joinProject() async {
    final project = _project;
    final selectedMember = _selectedMember;
    if (project == null || selectedMember == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Select a member name to continue.')),
      );
      return;
    }

    final projectId = (project['id'] ?? '').toString();
    final projectName = (project['name'] ?? '').toString();
    if (projectId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Invalid project data.')),
      );
      return;
    }

    try {
      await SessionService.saveProjectSession(
        projectId: projectId,
        projectName: projectName,
        members: _members,
        memberName: selectedMember,
      );

      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => const LiveBoardScreen(),
        ),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to save session: $error')),
      );
    }
  }

  List<String> _parseMembers(dynamic rawMembers) {
    if (rawMembers == null) return const [];

    if (rawMembers is List) {
      return rawMembers
          .map((member) => member.toString().trim())
          .where((member) => member.isNotEmpty)
          .toList();
    }

    if (rawMembers is String && rawMembers.isNotEmpty) {
      try {
        final decoded = jsonDecode(rawMembers);
        if (decoded is List) {
          return _parseMembers(decoded);
        }
      } catch (_) {
        return rawMembers
            .split(',')
            .map((member) => member.trim())
            .where((member) => member.isNotEmpty)
            .toList();
      }
    }

    return const [];
  }

  List<String> get _members => _parseMembers(_project?['members']);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Join Project'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _joinCodeController,
              textCapitalization: TextCapitalization.characters,
              decoration: InputDecoration(
                labelText: 'Join Code',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _isLoading ? null : _fetchProject,
              child: Text(_isLoading ? 'Fetching...' : 'Find Project'),
            ),
            const SizedBox(height: 24),
            if (_project != null) ...[
              Text(
                (_project?['name'] ?? 'Project').toString(),
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Select your name:',
                style: TextStyle(
                  color: Colors.grey.shade400,
                ),
              ),
              const SizedBox(height: 12),
              if (_members.isEmpty)
                Text(
                  'This project has no members yet — ask the admin to add members first.',
                  style: TextStyle(
                    color: Colors.orange.shade300,
                    fontSize: 15,
                    height: 1.4,
                  ),
                )
              else
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: _members
                      .map(
                        (member) => ChoiceChip(
                          label: Text(member),
                          selected: _selectedMember == member,
                          onSelected: (_) {
                            setState(() {
                              _selectedMember = member;
                            });
                          },
                        ),
                      )
                      .toList(),
                ),
              const Spacer(),
              ElevatedButton(
                onPressed: _selectedMember == null ||
                        _isLoading ||
                        _members.isEmpty
                    ? null
                    : _joinProject,
                child: const Text('Continue to Live Board'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
