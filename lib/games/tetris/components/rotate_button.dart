import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'control_button.dart';

/// 旋转按钮组件
class RotateButton extends StatelessWidget {
  final bool isPaused;
  final bool isGameOver;
  final Function(LogicalKeyboardKey) onKeyPress;

  const RotateButton({
    super.key,
    required this.isPaused,
    required this.isGameOver,
    required this.onKeyPress,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(right: 20),
      child: ControlButton(
        icon: Icons.rotate_left,
        onPressed: () {
          if (!isPaused && !isGameOver) {
            onKeyPress(LogicalKeyboardKey.arrowUp);
          }
        },
        tooltip: '旋转 (↑ 或 W)',
        color: Colors.green.shade400,
      ),
    );
  }
}