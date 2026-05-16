import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:screenshot/screenshot.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/task_model.dart';
import '../services/supabase_service.dart';
import '../widgets/member_progress_tile.dart';
import 'home_screen.dart';

class ReceiptScreen extends StatefulWidget {
  const ReceiptScreen({super.key});

  @override
  State<ReceiptScreen> createState() =>
      _ReceiptScreenState();
}

class _ReceiptScreenState
    extends State<ReceiptScreen> {
  bool _isLoading = true;

  List<TaskModel> _tasks = [];
  List<String> _members = [];

  final ScreenshotController
      _screenshotController =
      ScreenshotController();

  @override
  void initState() {
    super.initState();
    _loadReceiptData();
  }

  Future<void> _loadReceiptData() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final prefs =
          await SharedPreferences.getInstance();

      final projectId =
          prefs.getString('projectId') ?? '';

      if (projectId.isEmpty) {
        if (!mounted) return;

        setState(() {
          _isLoading = false;
        });

        return;
      }

      final project =
          await SupabaseService
              .fetchProjectByJoinCode(
        projectId,
      );

      final taskRows =
          await SupabaseService
              .fetchTasksForProject(
        projectId,
      );

      final members =
          (project?['members']
                      as List<dynamic>? ??
                  [])
              .map((item) => item.toString())
              .toList();

      if (!mounted) return;

      setState(() {
        _members = members;

        _tasks =
            taskRows.map(TaskModel.fromJson).toList();

        _isLoading = false;
      });
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Failed to load receipt: $error',
          ),
        ),
      );

      setState(() {
        _isLoading = false;
      });
    }
  }

  double _scoreForMember(String member) {
    final assigned =
        _tasks.where(
      (task) => task.assignedTo == member,
    ).toList();

    if (assigned.isEmpty) return 0;

    final doneCount =
        assigned.where((task) => task.isDone).length;

    return (doneCount / assigned.length) * 100;
  }

  String _verdictFromScore(double score) {
  if (score >= 100) return 'Carried';

  if (score >= 70) return 'Solid';

  if (score >= 30) return 'Barely There';

  return 'Ghost';
}
  Future<void> _shareReceipt() async {
    try {
      final Uint8List? image =
          await _screenshotController.capture();

      if (image == null) return;

      final directory =
          await getTemporaryDirectory();

      final imagePath =
          await File(
        '${directory.path}/receipt.png',
      ).create();

      await imagePath.writeAsBytes(image);

      await Share.shareXFiles(
        [XFile(imagePath.path)],
        text:
            'GroupReceipt Contribution Receipt',
      );
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Failed to share receipt: $error',
          ),
        ),
      );
    }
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
        title: const Text('Receipt'),

        actions: [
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
          : Screenshot(
              controller:
                  _screenshotController,

              child: Padding(
                padding:
                    const EdgeInsets.all(24),

                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment
                          .stretch,

                  children: [
                    const Text(
                      'Contribution Scoreboard',

                      style: TextStyle(
                        fontSize: 24,
                        fontWeight:
                            FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 16),

                    Expanded(
                      child: _members.isEmpty
                          ? Center(
                              child: Text(
                                'No members found.',

                                style: TextStyle(
                                  color: Colors
                                      .grey
                                      .shade500,
                                ),
                              ),
                            )
                          : ListView(
                              children: _members
                                  .map((member) {
                                final score =
                                    _scoreForMember(
                                  member,
                                );

                                return MemberProgressTile(
                                  memberName:
                                      member,

                                  score: score,

                                  verdict:
                                      _verdictFromScore(
                                    score,
                                  ),
                                );
                              }).toList(),
                            ),
                    ),

                    ElevatedButton.icon(
                      onPressed:
                          _shareReceipt,

                      icon:
                          const Icon(Icons.share),

                      label: const Text(
                        'Share Receipt',
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}