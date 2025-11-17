import 'package:flutter/material.dart';
import 'control_button.dart';

/// 游戏控制按钮组组件
class GameControlButtons extends StatelessWidget {
  final bool isPaused;
  final VoidCallback onStartResumePressed;
  final VoidCallback onResetPressed;

  const GameControlButtons({
    super.key,
    required this.isPaused,
    required this.onStartResumePressed,
    required this.onResetPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(right: 20),
      child: Row(
        children: [
          ControlButton(
            icon: isPaused ? Icons.play_arrow : Icons.pause,
            onPressed: onStartResumePressed,
            tooltip: '暂停/继续 (P)',
            color: Colors.red.shade400,
          ),
          const SizedBox(width: 8),
          ControlButton(
            icon: Icons.refresh,
            onPressed: onResetPressed,
            tooltip: '重置游戏',
            color: Colors.grey.shade400,
          ),
        ],
      ),
    );
  }
}