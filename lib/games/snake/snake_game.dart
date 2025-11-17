import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flame/game.dart';
import '../base_game_widget.dart';
import 'snake_game_engine.dart';

// 定义意图类用于键盘快捷键
class _MoveUpIntent extends Intent {
  const _MoveUpIntent();
}

class _MoveDownIntent extends Intent {
  const _MoveDownIntent();
}

class _MoveLeftIntent extends Intent {
  const _MoveLeftIntent();
}

class _MoveRightIntent extends Intent {
  const _MoveRightIntent();
}

class SnakeGameWidget extends BaseGameWidget {
  const SnakeGameWidget({super.key});

  @override
  State<SnakeGameWidget> createState() => _SnakeGameWidgetState();
}

class _SnakeGameWidgetState extends BaseGameState<SnakeGameWidget> {
  late SnakeGameEngine _gameEngine;
  late FocusNode _focusNode;
  
  @override
  void initState() {
    super.initState();
    _gameEngine = SnakeGameEngine();
    _focusNode = FocusNode();
    // 游戏默认暂停，需要手动开始
    _gameEngine.pauseEngine();
    
    // 延迟获取焦点，确保Widget树构建完成
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _focusNode.requestFocus();
    });
  }
  
  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }
  
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // 游戏控制栏
        Container(
          padding: const EdgeInsets.all(16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              ElevatedButton.icon(
                onPressed: () {
                  if (_gameEngine.isPaused) {
                    startGame();
                  } else {
                    pauseGame();
                  }
                },
                icon: Icon(_gameEngine.isPaused ? Icons.play_arrow : Icons.pause),
                label: Text(_gameEngine.isPaused ? '开始' : '暂停'),
              ),
              ElevatedButton.icon(
                onPressed: resetGame,
                icon: const Icon(Icons.refresh),
                label: const Text('重置'),
              ),
            ],
          ),
        ),
        
        // 分数显示
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Text(
            '分数: ${_gameEngine.score}',
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        const SizedBox(height: 8),
        
        // 游戏区域 - 使用Shortcuts和Actions处理键盘事件
        Expanded(
          child: Shortcuts(
            shortcuts: {
              // 方向键
              LogicalKeySet(LogicalKeyboardKey.arrowUp): const _MoveUpIntent(),
              LogicalKeySet(LogicalKeyboardKey.arrowDown): const _MoveDownIntent(),
              LogicalKeySet(LogicalKeyboardKey.arrowLeft): const _MoveLeftIntent(),
              LogicalKeySet(LogicalKeyboardKey.arrowRight): const _MoveRightIntent(),
              // WASD键
              LogicalKeySet(LogicalKeyboardKey.keyW): const _MoveUpIntent(),
              LogicalKeySet(LogicalKeyboardKey.keyS): const _MoveDownIntent(),
              LogicalKeySet(LogicalKeyboardKey.keyA): const _MoveLeftIntent(),
              LogicalKeySet(LogicalKeyboardKey.keyD): const _MoveRightIntent(),
            },
            child: Actions(
              actions: {
                _MoveUpIntent: CallbackAction<_MoveUpIntent>(
                  onInvoke: (_) {
                    _gameEngine.handleKeyPress(LogicalKeyboardKey.arrowUp);
                    return null;
                  },
                ),
                _MoveDownIntent: CallbackAction<_MoveDownIntent>(
                  onInvoke: (_) {
                    _gameEngine.handleKeyPress(LogicalKeyboardKey.arrowDown);
                    return null;
                  },
                ),
                _MoveLeftIntent: CallbackAction<_MoveLeftIntent>(
                  onInvoke: (_) {
                    _gameEngine.handleKeyPress(LogicalKeyboardKey.arrowLeft);
                    return null;
                  },
                ),
                _MoveRightIntent: CallbackAction<_MoveRightIntent>(
                  onInvoke: (_) {
                    _gameEngine.handleKeyPress(LogicalKeyboardKey.arrowRight);
                    return null;
                  },
                ),
              },
              child: Focus(
                autofocus: true,
                focusNode: _focusNode,
                child: Listener(
                  onPointerDown: (_) {
                    // 点击游戏区域时确保获取焦点
                    if (!_focusNode.hasFocus) {
                      _focusNode.requestFocus();
                    }
                  },
                  child: GameWidget<SnakeGameEngine>.controlled(
                    gameFactory: () => _gameEngine,
                  ),
                ),
              ),
            ),
          ),
        ),
        
        // 控制说明
        Container(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              const Text(
                '控制说明',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                '方向键 ↑↓←→ 或 WASD 控制方向',
                style: TextStyle(fontSize: 14),
              ),
              const SizedBox(height: 16),
              // 方向控制按钮（移动端/备用）
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_upward),
                    onPressed: () => _gameEngine.changeDirection(Vector2(0, -1)),
                    tooltip: '向上 (↑ 或 W)',
                  ),
                ],
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back),
                    onPressed: () => _gameEngine.changeDirection(Vector2(-1, 0)),
                    tooltip: '向左 (← 或 A)',
                  ),
                  const SizedBox(width: 40),
                  IconButton(
                    icon: const Icon(Icons.arrow_forward),
                    onPressed: () => _gameEngine.changeDirection(Vector2(1, 0)),
                    tooltip: '向右 (→ 或 D)',
                  ),
                ],
              ),
              IconButton(
                icon: const Icon(Icons.arrow_downward),
                onPressed: () => _gameEngine.changeDirection(Vector2(0, 1)),
                tooltip: '向下 (↓ 或 S)',
              ),
            ],
          ),
        ),
      ],
    );
  }
  
  @override
  void onGameStart() {
    _gameEngine.resumeEngine();
    setState(() {}); // 更新UI状态
  }
  
  @override
  void onGamePause() {
    _gameEngine.pauseEngine();
    setState(() {}); // 更新UI状态
  }
  
  @override
  void onGameReset() {
    _gameEngine.reset();
    _gameEngine.pauseEngine(); // 重置后暂停
    setState(() {}); // 更新UI状态
  }
}

