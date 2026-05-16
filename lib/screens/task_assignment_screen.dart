import 'package:flutter/material.dart';

import '../services/supabase_service.dart';
import 'project_dashboard_screen.dart';

class TaskAssignmentScreen extends StatefulWidget {
  const TaskAssignmentScreen({
    super.key,
    required this.projectId,
    required this.members,
  });

  final String projectId;
  final List<String> members;

  @override
  State<TaskAssignmentScreen> createState() =>
      _TaskAssignmentScreenState();
}

class _TaskAssignmentScreenState
    extends State<TaskAssignmentScreen> {
  static const List<String> _categories = [
    'Frontend',
    'Backend',
    'Database',
    'UI/UX',
    'Testing',
    'Documentation',
    'Research',
    'Deployment',
    'Presentation',
    'Other',
  ];

  final TextEditingController _titleController =
      TextEditingController();

  String _selectedCategory = _categories.first;

  String? _selectedMember;

  bool _isSaving = false;

  final List<Map<String, String>> _draftTasks =
      [];

  @override
  void initState() {
    super.initState();

    if (widget.members.isNotEmpty) {
      _selectedMember = widget.members.first;
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  void _addTask() {
    final title =
        _titleController.text.trim();

    final assigned =
        _selectedMember;

    if (title.isEmpty ||
        assigned == null ||
        assigned.isEmpty) {
      ScaffoldMessenger.of(context)
          .showSnackBar(
        const SnackBar(
          content:
              Text('Add a title and assignee.'),
        ),
      );

      return;
    }

    setState(() {
      _draftTasks.add({
        'title': title,
        'category': _selectedCategory,
        'assigned_to': assigned,
      });

      _titleController.clear();

      _selectedCategory =
          _categories.first;
    });
  }

  Future<void> _finishSetup() async {
    if (_isSaving) return;

    setState(() {
      _isSaving = true;
    });

    try {
      final payload = _draftTasks
          .map(
            (task) => {
              'project_id':
                  widget.projectId,
              'title':
                  task['title'],
              'category':
                  task['category'],
              'assigned_to':
                  task['assigned_to'],
              'status': 'pending',
              'evidence_url': null,
            },
          )
          .toList();

      await SupabaseService.addTasks(
        payload,
      );

      if (!mounted) return;

      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(
          builder: (_) =>
              const ProjectDashboardScreen(),
        ),
        (route) => false,
      );
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(
        SnackBar(
          content: Text(
            'Failed to save tasks: $error',
          ),
        ),
      );
    } finally {
      if (!mounted) return;

      setState(() {
        _isSaving = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title:
            const Text('Task Assignment'),
      ),

      body: Padding(
        padding:
            const EdgeInsets.all(24),

        child: Column(
          crossAxisAlignment:
              CrossAxisAlignment.stretch,

          children: [
            Text(
              'Project ID: ${widget.projectId}',

              style: TextStyle(
                color:
                    Colors.grey.shade400,
              ),
            ),

            const SizedBox(height: 18),

            TextField(
              controller:
                  _titleController,

              decoration: InputDecoration(
                labelText: 'Task Title',

                hintText:
                    'Enter task name',

                border:
                    OutlineInputBorder(
                  borderRadius:
                      BorderRadius
                          .circular(16),
                ),
              ),
            ),

            const SizedBox(height: 12),

            DropdownButtonFormField<String>(
              value:
                  _selectedCategory,

              decoration: InputDecoration(
                labelText:
                    'Task Category',

                border:
                    OutlineInputBorder(
                  borderRadius:
                      BorderRadius
                          .circular(16),
                ),
              ),

              items: _categories
                  .map(
                    (category) =>
                        DropdownMenuItem(
                      value: category,
                      child:
                          Text(category),
                    ),
                  )
                  .toList(),

              onChanged: (value) {
                if (value == null) return;

                setState(() {
                  _selectedCategory =
                      value;
                });
              },
            ),

            const SizedBox(height: 12),

            DropdownButtonFormField<String>(
              value:
                  _selectedMember,

              decoration: InputDecoration(
                labelText:
                    'Assign Member',

                border:
                    OutlineInputBorder(
                  borderRadius:
                      BorderRadius
                          .circular(16),
                ),
              ),

              items: widget.members
                  .map(
                    (member) =>
                        DropdownMenuItem(
                      value: member,
                      child:
                          Text(member),
                    ),
                  )
                  .toList(),

              onChanged: (value) {
                setState(() {
                  _selectedMember =
                      value;
                });
              },
            ),

            const SizedBox(height: 12),

            ElevatedButton(
              onPressed: _addTask,
              child:
                  const Text('Add Task'),
            ),

            const SizedBox(height: 16),

            Expanded(
              child: _draftTasks.isEmpty
                  ? Center(
                      child: Text(
                        'No tasks added yet.',

                        style: TextStyle(
                          color: Colors
                              .grey
                              .shade500,
                        ),
                      ),
                    )
                  : ListView.builder(
                      itemCount:
                          _draftTasks.length,

                      itemBuilder:
                          (context, index) {
                        final task =
                            _draftTasks[
                                index];

                        return ListTile(
                          contentPadding:
                              const EdgeInsets
                                  .symmetric(
                            horizontal: 8,
                          ),

                          title: Text(
                            task['title'] ??
                                '',
                          ),

                          subtitle: Text(
                            '${task['category']} • ${task['assigned_to']}',
                          ),

                          trailing:
                              IconButton(
                            icon: const Icon(
                              Icons
                                  .delete_outline,
                            ),

                            onPressed: () {
                              setState(() {
                                _draftTasks
                                    .removeAt(
                                  index,
                                );
                              });
                            },
                          ),
                        );
                      },
                    ),
            ),

            const SizedBox(height: 8),

            ElevatedButton(
              onPressed:
                  _isSaving
                      ? null
                      : _finishSetup,

              child: Text(
                _isSaving
                    ? 'Saving...'
                    : 'Finish Setup',
              ),
            ),
          ],
        ),
      ),
    );
  }
}