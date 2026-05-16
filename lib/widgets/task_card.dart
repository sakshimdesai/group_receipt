import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/task_model.dart';

class TaskCard extends StatelessWidget {
  const TaskCard({
    super.key,
    required this.task,
    this.onMarkDone,
  });

  final TaskModel task;
  final VoidCallback? onMarkDone;

  Future<void> _openEvidenceUrl(String url) async {
    final uri = Uri.parse(url);

    if (await canLaunchUrl(uri)) {
     await launchUrl(
  uri,
  mode: LaunchMode.platformDefault,
);
      
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDone = task.isDone;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A1A),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            task.title,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),

          const SizedBox(height: 8),

          Text(
            'Category: ${task.category}',
            style: TextStyle(color: Colors.grey.shade300),
          ),

          Text(
            'Assigned: ${task.assignedTo}',
            style: TextStyle(color: Colors.grey.shade300),
          ),

          Text(
            'Status: ${task.status}',
            style: TextStyle(
              color: isDone
                  ? Colors.greenAccent
                  : Colors.orangeAccent,
            ),
          ),

          // SHOW EVIDENCE URL
          if (isDone &&
              task.evidenceUrl != null &&
              task.evidenceUrl!.isNotEmpty) ...[
            const SizedBox(height: 10),

            const Text(
              'Evidence:',
              style: TextStyle(
                fontWeight: FontWeight.w600,
              ),
            ),

            const SizedBox(height: 4),

            GestureDetector(
              onTap: () => _openEvidenceUrl(task.evidenceUrl!),
              child: Text(
                task.evidenceUrl!,
                style: const TextStyle(
                  color: Colors.blueAccent,
                  decoration: TextDecoration.underline,
                ),
              ),
            ),
          ],

          // MARK DONE BUTTON
          if (onMarkDone != null && !isDone) ...[
            const SizedBox(height: 10),

            ElevatedButton(
              onPressed: onMarkDone,
              child: const Text('Mark as Done'),
            ),
          ],
        ],
      ),
    );
  }
}