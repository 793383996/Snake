import 'package:flutter/material.dart';

/// 游戏控制栏组件
class GameControlBar extends StatelessWidget {
  final bool isGameOver;
  final bool isPaused;
  final VoidCallback onStartResumePressed;
  final VoidCallback onResetPressed;

  const GameControlBar({
    super.key,
    required this.isGameOver,
    required this.isPaused,
    required this.onStartResumePressed,
    required this.onResetPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.blue.shade50,
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(16),
          bottomRight: Radius.circular(16),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.blue.withAlpha((Colors.blue.a * 0.2).round()),
            spreadRadius: 1,
            blurRadius: 5,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          ElevatedButton.icon(
            onPressed: onStartResumePressed,
            icon: Icon(isGameOver
                ? Icons.refresh
                : (isPaused ? Icons.play_arrow : Icons.pause)),
            label: Text(isGameOver ? '重新开始' : (isPaused ? '开始' : '暂停')),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blue.shade300,
              foregroundColor: Colors.white,
              elevation: 3,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
          ElevatedButton.icon(
            onPressed: onResetPressed,
            icon: const Icon(Icons.refresh),
            label: const Text('重置'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green.shade300,
              foregroundColor: Colors.white,
              elevation: 3,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ],
      ),
    );
  }
}