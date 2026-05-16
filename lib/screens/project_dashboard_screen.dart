import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../services/session_service.dart';
import 'home_screen.dart';
import 'live_board_screen.dart';
import 'task_assignment_screen.dart';

class ProjectDashboardScreen extends StatefulWidget {
  const ProjectDashboardScreen({
    super.key,
    this.projectId,
    this.projectName,
    this.members,
  });

  final String? projectId;
  final String? projectName;
  final List<String>? members;

  @override
  State<ProjectDashboardScreen> createState() =>
      _ProjectDashboardScreenState();
}

class _ProjectDashboardScreenState
    extends State<ProjectDashboardScreen> {
  bool _isLoading = true;

  String _projectName = '';
  String _joinCode = '';

  List<String> _members = [];

  @override
  void initState() {
    super.initState();
    _loadSession();
  }

  Future<void> _loadSession() async {
    if (widget.projectId != null &&
        widget.projectName != null &&
        widget.members != null) {
      setState(() {
        _projectName = widget.projectName!;
        _joinCode = widget.projectId!;
        _members = widget.members!;
        _isLoading = false;
      });

      return;
    }

    final session =
        await SessionService.loadProjectSession();

    if (!mounted) return;

    if (session == null) {
      Navigator.pop(context);

      return;
    }

    setState(() {
      _projectName = session.projectName;
      _joinCode = session.projectId;
      _members = session.members;
      _isLoading = false;
    });
  }

  Future<void> _copyJoinCode() async {
    await Clipboard.setData(
      ClipboardData(text: _joinCode),
    );

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Join code copied to clipboard.',
        ),
      ),
    );
  }

  void _openAddTasks() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => TaskAssignmentScreen(
          projectId: _joinCode,
          members: _members,
        ),
      ),
    );
  }

  Future<void> _openLiveBoard() async {
    await SessionService.saveProjectSession(
      projectId: _joinCode,
      projectName: _projectName,
      members: _members,
      memberName: 'Admin',
    );

    if (!mounted) return;

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) =>
            const LiveBoardScreen(),
      ),
    );
  }

  void _goHome() {
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        builder: (_) => const HomeScreen(),
      ),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Project Dashboard'),

        actions: [
          IconButton(
            onPressed: _goHome,
            icon: const Icon(Icons.home_rounded),
          ),
        ],
      ),

      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(),
            )
          : Padding(
              padding: const EdgeInsets.all(24),

              child: Column(
                crossAxisAlignment:
                    CrossAxisAlignment.stretch,

                children: [
                  Text(
                    _projectName.isEmpty
                        ? 'Your Project'
                        : _projectName,

                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 8),

                  Text(
                    'Share this join code with your team',

                    style: TextStyle(
                      color: Colors.grey.shade400,
                      fontSize: 16,
                    ),
                  ),

                  const SizedBox(height: 24),

                  Container(
                    width: double.infinity,

                    padding:
                        const EdgeInsets.symmetric(
                      vertical: 32,
                      horizontal: 24,
                    ),

                    decoration: BoxDecoration(
                      color: const Color(0xFF1A1A1A),

                      borderRadius:
                          BorderRadius.circular(20),

                      border: Border.all(
                        color:
                            Colors.deepPurpleAccent
                                .withOpacity(0.4),

                        width: 2,
                      ),

                      boxShadow: [
                        BoxShadow(
                          color:
                              Colors.deepPurpleAccent
                                  .withOpacity(0.15),

                          blurRadius: 20,
                          spreadRadius: 2,
                        ),
                      ],
                    ),

                    child: Column(
                      children: [
                        Text(
                          'JOIN CODE',

                          style: TextStyle(
                            color:
                                Colors.grey.shade500,

                            fontSize: 14,
                            letterSpacing: 2,

                            fontWeight:
                                FontWeight.w600,
                          ),
                        ),

                        const SizedBox(height: 12),

                        Text(
                          _joinCode,

                          textAlign: TextAlign.center,

                          style: const TextStyle(
                            fontSize: 40,
                            fontWeight:
                                FontWeight.bold,

                            letterSpacing: 6,

                            color:
                                Colors.deepPurpleAccent,
                          ),
                        ),

                        const SizedBox(height: 16),

                        TextButton.icon(
                          onPressed: _copyJoinCode,

                          icon: const Icon(
                            Icons.copy_rounded,
                            size: 18,
                          ),

                          label:
                              const Text('Copy code'),
                        ),
                      ],
                    ),
                  ),

                  const Spacer(),

                  SizedBox(
                    width: double.infinity,

                    child: ElevatedButton(
                      onPressed: _openAddTasks,

                      child:
                          const Text('Add Tasks'),
                    ),
                  ),

                  const SizedBox(height: 14),

                  SizedBox(
                    width: double.infinity,

                    child: OutlinedButton(
                      onPressed: _openLiveBoard,

                      child: const Text(
                        'View Live Board',
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}