import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flame/game.dart';
import '../keyboard_intents.dart';

/// 游戏区域组件 - 负责显示游戏主界面和处理键盘事件
class GameArea extends StatelessWidget {
  final FlameGame gameEngine;
  final FocusNode focusNode;
  final bool isPaused;
  final bool isGameOver;
  final VoidCallback onRequestFocus;
  final Function(LogicalKeyboardKey) onKeyPress;
  final VoidCallback onStartGame;
  final VoidCallback onPauseGame;

  const GameArea({
    super.key,
    required this.gameEngine,
    required this.focusNode,
    required this.isPaused,
    required this.isGameOver,
    required this.onRequestFocus,
    required this.onKeyPress,
    required this.onStartGame,
    required this.onPauseGame,
  });

  @override
  Widget build(BuildContext context) {
    // 使用一个简单的容器，确保它填充整个可用空间
    return Container(
      margin: const EdgeInsets.all(8),
      width: double.infinity,
      height: double.infinity,
      child: Focus(
        focusNode: focusNode,
        child: Shortcuts(
          shortcuts: {
            // 方向键
            LogicalKeySet(LogicalKeyboardKey.arrowLeft): const MoveLeftIntent(),
            LogicalKeySet(LogicalKeyboardKey.arrowRight):
                const MoveRightIntent(),
            LogicalKeySet(LogicalKeyboardKey.arrowDown): const MoveDownIntent(),
            LogicalKeySet(LogicalKeyboardKey.arrowUp): const RotateIntent(),
            // WASD键
            LogicalKeySet(LogicalKeyboardKey.keyA): const MoveLeftIntent(),
            LogicalKeySet(LogicalKeyboardKey.keyD): const MoveRightIntent(),
            LogicalKeySet(LogicalKeyboardKey.keyS): const MoveDownIntent(),
            LogicalKeySet(LogicalKeyboardKey.keyW): const RotateIntent(),
            // 其他控制键
            LogicalKeySet(LogicalKeyboardKey.space): const HardDropIntent(),
            LogicalKeySet(LogicalKeyboardKey.keyP): const PauseIntent(),
          },
          child: Actions(
            actions: {
              MoveLeftIntent: CallbackAction<MoveLeftIntent>(
                onInvoke: (_) {
                  if (!isPaused && !isGameOver) {
                    onKeyPress(LogicalKeyboardKey.arrowLeft);
                  }
                  return null;
                },
              ),
              MoveRightIntent: CallbackAction<MoveRightIntent>(
                onInvoke: (_) {
                  if (!isPaused && !isGameOver) {
                    onKeyPress(LogicalKeyboardKey.arrowRight);
                  }
                  return null;
                },
              ),
              MoveDownIntent: CallbackAction<MoveDownIntent>(
                onInvoke: (_) {
                  if (!isPaused && !isGameOver) {
                    onKeyPress(LogicalKeyboardKey.arrowDown);
                  }
                  return null;
                },
              ),
              RotateIntent: CallbackAction<RotateIntent>(
                onInvoke: (_) {
                  if (!isPaused && !isGameOver) {
                    onKeyPress(LogicalKeyboardKey.arrowUp);
                  }
                  return null;
                },
              ),
              HardDropIntent: CallbackAction<HardDropIntent>(
                onInvoke: (_) {
                  if (!isPaused && !isGameOver) {
                    onKeyPress(LogicalKeyboardKey.space);
                  }
                  return null;
                },
              ),
              PauseIntent: CallbackAction<PauseIntent>(
                onInvoke: (_) {
                  if (!isGameOver) {
                    if (isPaused) {
                      onStartGame();
                    } else {
                      onPauseGame();
                    }
                  }
                  return null;
                },
              ),
            },
            // 直接使用GameWidget，让它填充整个容器
            child: GameWidget(
              game: gameEngine,
            ),
          ),
        ),
      ),
    );
  }
}