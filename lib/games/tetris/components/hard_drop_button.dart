import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'control_button.dart';

/// 快速下落按钮组件
class HardDropButton extends StatelessWidget {
  final bool isPaused;
  final bool isGameOver;
  final Function(LogicalKeyboardKey) onKeyPress;

  const HardDropButton({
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
        icon: Icons.keyboard_double_arrow_down,
        onPressed: () {
          if (!isPaused && !isGameOver) {
            onKeyPress(LogicalKeyboardKey.space);
          }
        },
        tooltip: '快速下落 (空格)',
        color: Colors.purple.shade400,
      ),
    );
  }
}