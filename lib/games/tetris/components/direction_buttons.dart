import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'control_button.dart';

/// 方向按钮组组件
class DirectionButtons extends StatelessWidget {
  final bool isPaused;
  final bool isGameOver;
  final Function(LogicalKeyboardKey) onKeyPress;

  const DirectionButtons({
    super.key,
    required this.isPaused,
    required this.isGameOver,
    required this.onKeyPress,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(right: 20),
      child: Row(
        children: [
          ControlButton(
            icon: Icons.arrow_back,
            onPressed: () {
              if (!isPaused && !isGameOver) {
                onKeyPress(LogicalKeyboardKey.arrowLeft);
              }
            },
            tooltip: '向左 (← 或 A)',
            color: Colors.blue.shade400,
          ),
          const SizedBox(width: 8),
          ControlButton(
            icon: Icons.arrow_downward,
            onPressed: () {
              if (!isPaused && !isGameOver) {
                onKeyPress(LogicalKeyboardKey.arrowDown);
              }
            },
            tooltip: '加速下落 (↓ 或 S)',
            color: Colors.orange.shade400,
          ),
          const SizedBox(width: 8),
          ControlButton(
            icon: Icons.arrow_forward,
            onPressed: () {
              if (!isPaused && !isGameOver) {
                onKeyPress(LogicalKeyboardKey.arrowRight);
              }
            },
            tooltip: '向右 (→ 或 D)',
            color: Colors.blue.shade400,
          ),
        ],
      ),
    );
  }
}
