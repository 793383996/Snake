import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'rotate_button.dart';
import 'direction_buttons.dart';
import 'hard_drop_button.dart';
import 'game_control_buttons.dart';

/// 控制按钮面板组件
class ControlButtonsPanel extends StatelessWidget {
  final bool isPaused;
  final bool isGameOver;
  final Function(LogicalKeyboardKey) onKeyPress;
  final VoidCallback onStartResumePressed;
  final VoidCallback onResetPressed;

  // 移除focusNode参数，避免与GameArea的焦点冲突
  const ControlButtonsPanel({
    super.key,
    required this.isPaused,
    required this.isGameOver,
    required this.onKeyPress,
    required this.onStartResumePressed,
    required this.onResetPressed,
  });

  @override
  Widget build(BuildContext context) {
    // 移除RawKeyboardListener，因为GameArea已经使用Shortcuts和Actions机制处理键盘事件
    return Container(
      padding: const EdgeInsets.all(16),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // 控制说明
            Container(
              margin: const EdgeInsets.only(right: 20),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '控制说明',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    '←→/A/D: 左右移动  ↓/S: 加速下落  ↑/W: 旋转  空格: 快速下落  P: 暂停',
                    style: TextStyle(fontSize: 14),
                    textAlign: TextAlign.left,
                  ),
                ],
              ),
            ),

            // 控制按钮 - 水平排列
            Row(
              children: [
                RotateButton(
                  isPaused: isPaused,
                  isGameOver: isGameOver,
                  onKeyPress: onKeyPress,
                ),
                DirectionButtons(
                  isPaused: isPaused,
                  isGameOver: isGameOver,
                  onKeyPress: onKeyPress,
                ),
                HardDropButton(
                  isPaused: isPaused,
                  isGameOver: isGameOver,
                  onKeyPress: onKeyPress,
                ),
                GameControlButtons(
                  isPaused: isPaused,
                  onStartResumePressed: onStartResumePressed,
                  onResetPressed: onResetPressed,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
