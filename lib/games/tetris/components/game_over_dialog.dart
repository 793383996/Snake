import 'package:flutter/material.dart';

/// 游戏结束对话框组件
class GameOverDialog extends StatelessWidget {
  final int score;
  final int lines;
  final int level;
  final VoidCallback onRestartPressed;
  final VoidCallback onBackPressed;

  const GameOverDialog({
    super.key,
    required this.score,
    required this.lines,
    required this.level,
    required this.onRestartPressed,
    required this.onBackPressed,
  });

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      title: Row(
        children: [
          Icon(
            Icons.sentiment_very_dissatisfied,
            color: Colors.red.shade400,
            size: 28,
          ),
          const SizedBox(width: 12),
          Text(
            '游戏结束',
            style: TextStyle(
              color: Colors.red.shade600,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '最终得分: $score',
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.blue,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '消除行数: $lines',
            style: const TextStyle(
              fontSize: 16,
              color: Colors.green,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '达到等级: $level',
            style: const TextStyle(
              fontSize: 16,
              color: Colors.orange,
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: onRestartPressed,
          style: TextButton.styleFrom(
            backgroundColor: Colors.blue.shade400,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(30),
            ),
          ),
          child: const Text('再玩一次'),
        ),
        TextButton(
          onPressed: onBackPressed,
          style: TextButton.styleFrom(
            backgroundColor: Colors.grey.shade400,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(30),
            ),
          ),
          child: const Text('返回'),
        ),
      ],
    );
  }
}