import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../base_game_widget.dart';
import 'package:flame/game.dart';
import 'tetris_game_engine.dart';

// 下一个方块预览组件
class _NextPiecePreview extends StatelessWidget {
  final Tetromino? nextPiece;

  const _NextPiecePreview({required this.nextPiece});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.blue.shade50,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.blue.shade200),
      ),
      child: Column(
        children: [
          Text(
            '下一个:',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.blue.shade700,
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            width: 80,
            height: 80,
            child: CustomPaint(
              painter: _NextPiecePainter(nextPiece: nextPiece),
            ),
          ),
        ],
      ),
    );
  }
}

// 下一个方块绘制器
class _NextPiecePainter extends CustomPainter {
  final Tetromino? nextPiece;
  final double cellSize = 16.0;

  _NextPiecePainter({required this.nextPiece});

  @override
  void paint(Canvas canvas, Size size) {
    if (nextPiece == null) return;

    // 计算居中位置
    final shapeWidth = nextPiece!.shape[0].length * cellSize;
    final shapeHeight = nextPiece!.shape.length * cellSize;
    final offsetX = (size.width - shapeWidth) / 2;
    final offsetY = (size.height - shapeHeight) / 2;

    // 绘制方块
    final paint = Paint()..color = nextPiece!.color;

    for (int row = 0; row < nextPiece!.shape.length; row++) {
      for (int col = 0; col < nextPiece!.shape[row].length; col++) {
        if (nextPiece!.shape[row][col] != 0) {
          canvas.drawRect(
            Rect.fromLTWH(
              offsetX + col * cellSize,
              offsetY + row * cellSize,
              cellSize - 2,
              cellSize - 2,
            ),
            paint,
          );
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return true;
  }
}

// 自定义控制按钮组件，使用更明亮、现代化的样式
class _ControlButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onPressed;
  final String tooltip;
  final Color color;

  const _ControlButton({
    required this.icon,
    required this.onPressed,
    required this.tooltip,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.3),
            spreadRadius: 1,
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onPressed,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Icon(
              icon,
              color: Colors.white,
              size: 24,
            ),
          ),
        ),
      ),
    );
  }
}

// 定义意图类用于键盘快捷键
class _MoveLeftIntent extends Intent {
  const _MoveLeftIntent();
}

class _MoveRightIntent extends Intent {
  const _MoveRightIntent();
}

class _MoveDownIntent extends Intent {
  const _MoveDownIntent();
}

class _RotateIntent extends Intent {
  const _RotateIntent();
}

class _HardDropIntent extends Intent {
  const _HardDropIntent();
}

class _PauseIntent extends Intent {
  const _PauseIntent();
}

class TetrisGameWidget extends BaseGameWidget {
  const TetrisGameWidget({super.key});

  @override
  State<TetrisGameWidget> createState() => _TetrisGameWidgetState();
}

class _TetrisGameWidgetState extends BaseGameState<TetrisGameWidget> {
  late TetrisGameEngine _gameEngine;
  late FocusNode _focusNode; // 用于管理键盘焦点

  @override
  void initState() {
    super.initState();
    _gameEngine = TetrisGameEngine();
    _focusNode = FocusNode(); // 初始化焦点节点
    // 游戏默认暂停，需要手动开始
    _gameEngine.pauseEngine();

    // 设置游戏结束回调
    _gameEngine.onGameOver = () {
      if (mounted) {
        onGameOver();
      }
    };

    // 监听游戏引擎状态变化
    _gameEngine.addListener(_onGameEngineUpdate);

    // 延迟获取焦点，确保Widget树构建完成
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _focusNode.requestFocus();
    });
  }

  @override
  void dispose() {
    _gameEngine.removeListener(_onGameEngineUpdate);
    _focusNode.dispose(); // 释放焦点节点
    super.dispose();
  }

  // 监听游戏引擎状态变化并更新UI
  void _onGameEngineUpdate() {
    if (mounted) {
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // 游戏控制栏 - 使用更明亮的背景色
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.blue.shade50,
            borderRadius: const BorderRadius.only(
              bottomLeft: Radius.circular(16),
              bottomRight: Radius.circular(16),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.blue.withOpacity(0.2),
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
                onPressed: () {
                  if (_gameEngine.isGameOver) {
                    resetGame();
                  } else if (_gameEngine.isPaused) {
                    startGame();
                  } else {
                    pauseGame();
                  }
                },
                icon: Icon(_gameEngine.isGameOver
                    ? Icons.refresh
                    : (_gameEngine.isPaused ? Icons.play_arrow : Icons.pause)),
                label: Text(_gameEngine.isGameOver
                    ? '重新开始'
                    : (_gameEngine.isPaused ? '开始' : '暂停')),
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
                onPressed: () {
                  resetGame();
                },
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
        ),

        // 游戏统计信息和下一个方块预览 - 使用更明亮的背景色
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          margin: const EdgeInsets.only(top: 8),
          decoration: BoxDecoration(
            color: Colors.grey.shade100,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.grey.withOpacity(0.2),
                spreadRadius: 1,
                blurRadius: 3,
                offset: const Offset(0, 1),
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              Column(
                children: [
                  Text(
                    '分数: ${_gameEngine.score}',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.blue.shade700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '行数: ${_gameEngine.lines}',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.green.shade700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '等级: ${_gameEngine.level}',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.orange.shade700,
                    ),
                  ),
                ],
              ),
              _NextPiecePreview(nextPiece: _gameEngine.nextPiece),
            ],
          ),
        ),
        const SizedBox(height: 8),

        // 游戏区域 - 使用Shortcuts和Actions处理键盘事件，添加更明亮的样式
        Expanded(
          child: Container(
            margin: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withOpacity(0.3),
                  spreadRadius: 2,
                  blurRadius: 8,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: GestureDetector(
                  onTap: () {
                    // 点击游戏区域时确保获取焦点
                    if (!_focusNode.hasFocus) {
                      _focusNode.requestFocus();
                    }
                  },
                  child: Shortcuts(
                    shortcuts: {
                      // 方向键
                      LogicalKeySet(LogicalKeyboardKey.arrowLeft):
                          const _MoveLeftIntent(),
                      LogicalKeySet(LogicalKeyboardKey.arrowRight):
                          const _MoveRightIntent(),
                      LogicalKeySet(LogicalKeyboardKey.arrowDown):
                          const _MoveDownIntent(),
                      LogicalKeySet(LogicalKeyboardKey.arrowUp):
                          const _RotateIntent(),
                      // WASD键
                      LogicalKeySet(LogicalKeyboardKey.keyA):
                          const _MoveLeftIntent(),
                      LogicalKeySet(LogicalKeyboardKey.keyD):
                          const _MoveRightIntent(),
                      LogicalKeySet(LogicalKeyboardKey.keyS):
                          const _MoveDownIntent(),
                      LogicalKeySet(LogicalKeyboardKey.keyW):
                          const _RotateIntent(),
                      // 其他控制键
                      LogicalKeySet(LogicalKeyboardKey.space):
                          const _HardDropIntent(),
                      LogicalKeySet(LogicalKeyboardKey.keyP):
                          const _PauseIntent(),
                    },
                    child: Actions(
                      actions: {
                        _MoveLeftIntent: CallbackAction<_MoveLeftIntent>(
                          onInvoke: (_) {
                            if (!_gameEngine.isPaused &&
                                !_gameEngine.isGameOver) {
                              _gameEngine
                                  .handleKeyPress(LogicalKeyboardKey.arrowLeft);
                            }
                            return null;
                          },
                        ),
                        _MoveRightIntent: CallbackAction<_MoveRightIntent>(
                          onInvoke: (_) {
                            if (!_gameEngine.isPaused &&
                                !_gameEngine.isGameOver) {
                              _gameEngine.handleKeyPress(
                                  LogicalKeyboardKey.arrowRight);
                            }
                            return null;
                          },
                        ),
                        _MoveDownIntent: CallbackAction<_MoveDownIntent>(
                          onInvoke: (_) {
                            if (!_gameEngine.isPaused &&
                                !_gameEngine.isGameOver) {
                              _gameEngine
                                  .handleKeyPress(LogicalKeyboardKey.arrowDown);
                            }
                            return null;
                          },
                        ),
                        _RotateIntent: CallbackAction<_RotateIntent>(
                          onInvoke: (_) {
                            if (!_gameEngine.isPaused &&
                                !_gameEngine.isGameOver) {
                              _gameEngine
                                  .handleKeyPress(LogicalKeyboardKey.arrowUp);
                            }
                            return null;
                          },
                        ),
                        _HardDropIntent: CallbackAction<_HardDropIntent>(
                          onInvoke: (_) {
                            if (!_gameEngine.isPaused &&
                                !_gameEngine.isGameOver) {
                              _gameEngine
                                  .handleKeyPress(LogicalKeyboardKey.space);
                            }
                            return null;
                          },
                        ),
                        _PauseIntent: CallbackAction<_PauseIntent>(
                          onInvoke: (_) {
                            if (!_gameEngine.isGameOver) {
                              // 直接调用TetrisGameWidget的暂停/继续方法，而不是让游戏引擎处理
                              if (_gameEngine.isPaused) {
                                startGame();
                              } else {
                                pauseGame();
                              }
                            }
                            return null;
                          },
                        ),
                      },
                      child: Focus(
                        autofocus: true,
                        focusNode: _focusNode,
                        child: Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [
                                Colors.blue.shade50,
                                Colors.cyan.shade50,
                              ],
                            ),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Center(
                            child: AspectRatio(
                              aspectRatio: 0.5, // 保持游戏板的宽高比
                              child: FittedBox(
                                fit: BoxFit.contain,
                                child: GestureDetector(
                                  onTap: () {
                                    // 点击游戏区域时获取焦点
                                    _requestFocus();
                                  },
                                  child: SizedBox(
                                    width: 300,
                                    height: 600,
                                    child: GameWidget(game: _gameEngine),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  )),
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
                '方向键 ←→ 或 A/D: 左右移动\n方向键 ↓ 或 S: 加速下落\n方向键 ↑ 或 W: 旋转方块\n空格键: 快速下落\nP键: 暂停/继续',
                style: TextStyle(fontSize: 14),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              // 控制按钮 - 使用更明亮、现代化的样式
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  Column(
                    children: [
                      _ControlButton(
                        icon: Icons.rotate_left,
                        onPressed: () {
                          if (!_gameEngine.isPaused &&
                              !_gameEngine.isGameOver) {
                            _gameEngine
                                .handleKeyPress(LogicalKeyboardKey.arrowUp);
                          }
                        },
                        tooltip: '旋转 (↑ 或 W)',
                        color: Colors.green.shade400,
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          _ControlButton(
                            icon: Icons.arrow_back,
                            onPressed: () {
                              if (!_gameEngine.isPaused &&
                                  !_gameEngine.isGameOver) {
                                _gameEngine.handleKeyPress(
                                    LogicalKeyboardKey.arrowLeft);
                              }
                            },
                            tooltip: '向左 (← 或 A)',
                            color: Colors.blue.shade400,
                          ),
                          const SizedBox(width: 20),
                          _ControlButton(
                            icon: Icons.arrow_downward,
                            onPressed: () {
                              if (!_gameEngine.isPaused &&
                                  !_gameEngine.isGameOver) {
                                _gameEngine.handleKeyPress(
                                    LogicalKeyboardKey.arrowDown);
                              }
                            },
                            tooltip: '加速下落 (↓ 或 S)',
                            color: Colors.orange.shade400,
                          ),
                          const SizedBox(width: 20),
                          _ControlButton(
                            icon: Icons.arrow_forward,
                            onPressed: () {
                              if (!_gameEngine.isPaused &&
                                  !_gameEngine.isGameOver) {
                                _gameEngine.handleKeyPress(
                                    LogicalKeyboardKey.arrowRight);
                              }
                            },
                            tooltip: '向右 (→ 或 D)',
                            color: Colors.blue.shade400,
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      _ControlButton(
                        icon: Icons.keyboard_double_arrow_down,
                        onPressed: () {
                          if (!_gameEngine.isPaused &&
                              !_gameEngine.isGameOver) {
                            _gameEngine
                                .handleKeyPress(LogicalKeyboardKey.space);
                          }
                        },
                        tooltip: '快速下落 (空格)',
                        color: Colors.purple.shade400,
                      ),
                    ],
                  ),
                  Column(
                    children: [
                      _ControlButton(
                        icon: _gameEngine.isPaused
                            ? Icons.play_arrow
                            : Icons.pause,
                        onPressed: () {
                          if (!_gameEngine.isGameOver) {
                            // 直接调用TetrisGameWidget的暂停/继续方法，确保状态同步
                            if (_gameEngine.isPaused) {
                              startGame();
                            } else {
                              pauseGame();
                            }
                          }
                        },
                        tooltip: '暂停/继续 (P)',
                        color: Colors.red.shade400,
                      ),
                      const SizedBox(height: 8),
                      _ControlButton(
                        icon: Icons.refresh,
                        onPressed: () {
                          resetGame();
                        },
                        tooltip: '重置游戏',
                        color: Colors.grey.shade400,
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  @override
  void onGameStart() {
    // 通知游戏引擎继续游戏，确保状态同步
    _gameEngine.resumeEngine();
    // 请求焦点，确保游戏可以接收键盘输入
    _requestFocus();
    setState(() {
      // 更新UI状态
    });
  }

  // 请求游戏区域获得焦点
  void _requestFocus() {
    if (_focusNode.canRequestFocus) {
      _focusNode.requestFocus();
    }
  }

  @override
  void onGamePause() {
    // 通知游戏引擎暂停游戏，确保状态同步
    _gameEngine.pauseEngine();
    setState(() {
      // 更新UI状态
    });
  }

  @override
  void onGameReset() {
    _gameEngine.reset();
  }

  @override
  void onGameOver() {
    // 直接调用endGame()来正确设置游戏状态
    // endGame()会调用onGameEnd()，这样可以避免重复调用
    endGame();

    // 延迟显示对话框，确保UI已更新
    Future.delayed(const Duration(milliseconds: 100), () {
      if (mounted) {
        _showGameOverDialog();
      }
    });
  }

  void _showGameOverDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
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
              '最终得分: ${_gameEngine.score}',
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.blue,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              '消除行数: ${_gameEngine.lines}',
              style: const TextStyle(
                fontSize: 16,
                color: Colors.green,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              '达到等级: ${_gameEngine.level}',
              style: const TextStyle(
                fontSize: 16,
                color: Colors.orange,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              resetGame();
            },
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
            onPressed: () {
              Navigator.of(context).pop();
              Navigator.of(context).pop(); // 返回游戏选择界面
            },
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
      ),
    );
  }
}
