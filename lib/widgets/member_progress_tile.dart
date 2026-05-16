import 'package:flutter/material.dart';

class MemberProgressTile extends StatelessWidget {
  const MemberProgressTile({
    super.key,
    required this.memberName,
    required this.score,
    required this.verdict,
  });

  final String memberName;
  final double score;
  final String verdict;

  @override
  Widget build(BuildContext context) {
    final normalized = (score / 100).clamp(0, 1).toDouble();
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
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(memberName, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.deepPurpleAccent.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(verdict),
              ),
            ],
          ),
          const SizedBox(height: 8),
          LinearProgressIndicator(
            value: normalized,
            minHeight: 8,
            backgroundColor: Colors.white12,
          ),
          const SizedBox(height: 6),
          Text('${score.toStringAsFixed(1)}%', style: TextStyle(color: Colors.grey.shade300)),
        ],
      ),
    );
  }
}
