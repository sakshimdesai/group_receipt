import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/task_model.dart';
import '../services/supabase_service.dart';
import '../widgets/task_card.dart';
import 'home_screen.dart';
import 'receipt_screen.dart';

class LiveBoardScreen extends StatefulWidget {
  const LiveBoardScreen({super.key});

  @override
  State<LiveBoardScreen> createState() =>
      _LiveBoardScreenState();
}

class _LiveBoardScreenState
    extends State<LiveBoardScreen> {
  bool _isLoading = true;

  String _projectId = '';
  String _projectName = '';
  String _memberName = '';

  List<TaskModel> _tasks = [];

  @override
  void initState() {
    super.initState();
    _loadBoard();
  }

  Future<void> _loadBoard() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final prefs =
          await SharedPreferences.getInstance();

      final projectId =
          prefs.getString('projectId') ?? '';

      final memberName =
          prefs.getString('memberName') ?? '';

      final projectName =
          prefs.getString('projectName') ?? '';

      if (projectId.isEmpty) {
        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'No joined project found.',
            ),
          ),
        );

        setState(() {
          _isLoading = false;
        });

        return;
      }

      final rows =
          await SupabaseService.fetchTasksForProject(
        projectId,
      );

      if (!mounted) return;

      setState(() {
        _projectId = projectId;
        _memberName = memberName;
        _projectName = projectName;

        _tasks =
            rows.map(TaskModel.fromJson).toList();

        _isLoading = false;
      });
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Failed to load live board: $error',
          ),
        ),
      );

      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _promptMarkDone(
    TaskModel task,
  ) async {
    final controller = TextEditingController();

    String? evidenceUrl;

    await showDialog<void>(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title:
                  const Text('Submit Evidence Link'),

              content: TextField(
                controller: controller,

                onChanged: (value) {
                  setDialogState(() {
                    evidenceUrl =
                        value.trim();
                  });
                },

                decoration:
                    const InputDecoration(
                  labelText:
                      'GitHub, Docs, Drive, Figma, etc.',
                ),
              ),

              actions: [
                TextButton(
                  onPressed: () =>
                      Navigator.pop(context),

                  child: const Text('Cancel'),
                ),

                ElevatedButton(
                  onPressed: (evidenceUrl ==
                              null ||
                          evidenceUrl!.isEmpty)
                      ? null
                      : () =>
                          Navigator.pop(context),

                  child: const Text('Submit'),
                ),
              ],
            );
          },
        );
      },
    );

    final url = controller.text.trim();

    if (url.isEmpty) return;

    try {
      await SupabaseService.markTaskAsDone(
        taskId: task.id,
        evidenceUrl: url,
      );

      await _loadBoard();
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Failed to update task: $error',
          ),
        ),
      );
    }
  }

  Map<String, List<TaskModel>>
      get _tasksByMember {
    final grouped = <String, List<TaskModel>>{};

    for (final task in _tasks) {
      grouped.putIfAbsent(
        task.assignedTo,
        () => [],
      );

      grouped[task.assignedTo]!.add(task);
    }

    return grouped;
  }

  int get _totalTasks => _tasks.length;

  int get _completedTasks =>
      _tasks.where((task) => task.isDone).length;

  int get _pendingTasks =>
      _tasks.where((task) => !task.isDone).length;

  int get _completionRate {
    if (_tasks.isEmpty) return 0;

    return ((_completedTasks / _totalTasks) *
            100)
        .round();
  }

  String get _topContributor {
    if (_tasks.isEmpty) return 'N/A';

    final scores = <String, int>{};

    for (final task in _tasks) {
      if (task.isDone) {
        scores[task.assignedTo] =
            (scores[task.assignedTo] ?? 0) + 1;
      }
    }

    if (scores.isEmpty) return 'N/A';

    final top = scores.entries.reduce(
      (a, b) => a.value > b.value ? a : b,
    );

    return top.key;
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
        title: const Text('Live Board'),

        actions: [
          IconButton(
            icon:
                const Icon(Icons.receipt_long),

            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) =>
                      const ReceiptScreen(),
                ),
              );
            },
          ),

          IconButton(
            onPressed: _goHome,
            icon:
                const Icon(Icons.home_rounded),
          ),
        ],
      ),

      body: _isLoading
          ? const Center(
              child:
                  CircularProgressIndicator(),
            )
          : RefreshIndicator(
              onRefresh: _loadBoard,

              child: ListView(
                padding:
                    const EdgeInsets.all(24),

                children: [
                  Text(
                    _projectName.isEmpty
                        ? 'Project $_projectId'
                        : _projectName,

                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight:
                          FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 6),

                  Text(
                    'Logged in as $_memberName',

                    style: TextStyle(
                      color:
                          Colors.grey.shade400,
                    ),
                  ),

                  const SizedBox(height: 20),

                  // ANALYTICS CARD
                  Container(
                    padding:
                        const EdgeInsets.all(18),

                    decoration: BoxDecoration(
                      color:
                          const Color(0xFF1A1A1A),

                      borderRadius:
                          BorderRadius.circular(
                        18,
                      ),

                      border: Border.all(
                        color:
                            Colors.white12,
                      ),
                    ),

                    child: Column(
                      crossAxisAlignment:
                          CrossAxisAlignment
                              .start,

                      children: [
                        const Text(
                          'Project Progress',

                          style: TextStyle(
                            fontSize: 18,
                            fontWeight:
                                FontWeight.bold,
                          ),
                        ),

                        const SizedBox(height: 14),

                        Text(
                          'Total Tasks: $_totalTasks',
                        ),

                        const SizedBox(height: 6),

                        Text(
                          'Completed: $_completedTasks',
                          style: const TextStyle(
                            color:
                                Colors.greenAccent,
                          ),
                        ),

                        const SizedBox(height: 6),

                        Text(
                          'Pending: $_pendingTasks',
                          style: const TextStyle(
                            color:
                                Colors.orangeAccent,
                          ),
                        ),

                        const SizedBox(height: 6),

                        Text(
                          'Completion Rate: $_completionRate%',
                        ),

                        const SizedBox(height: 6),

                        Text(
                          'Top Contributor: $_topContributor 👑',
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  if (_tasks.isEmpty)
                    Text(
                      'No tasks found yet.',

                      style: TextStyle(
                        color:
                            Colors.grey.shade500,
                      ),
                    )
                  else
                    ..._tasksByMember.entries
                        .map((entry) {
                      return Column(
                        crossAxisAlignment:
                            CrossAxisAlignment
                                .start,

                        children: [
                          Text(
                            entry.key,

                            style:
                                const TextStyle(
                              fontSize: 18,
                              fontWeight:
                                  FontWeight
                                      .w700,
                            ),
                          ),

                          const SizedBox(
                              height: 8),

                          ...entry.value.map(
                            (task) => TaskCard(
                              task: task,

                              onMarkDone:
                                  task.assignedTo ==
                                          _memberName
                                      ? () =>
                                          _promptMarkDone(
                                            task,
                                          )
                                      : null,
                            ),
                          ),

                          const SizedBox(
                              height: 10),
                        ],
                      );
                    }),
                ],
              ),
            ),
    );
  }
}