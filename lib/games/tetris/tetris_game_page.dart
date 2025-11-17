import 'package:flutter/material.dart';
import '../base_game_widget.dart';
import 'game_engine.dart';
import 'components/game_area.dart';
import 'components/control_buttons_panel.dart';
import 'components/game_over_dialog.dart';

class TetrisGameWidget extends BaseGameWidget {
  const TetrisGameWidget({super.key});

  @override
  State<TetrisGameWidget> createState() => _TetrisGameWidgetState();
}

class _TetrisGameWidgetState extends BaseGameState<TetrisGameWidget> {
  late TetrisEngine _gameEngine;
  late FocusNode _focusNode; // 用于管理键盘焦点

  @override
  void initState() {
    super.initState();
    _gameEngine = TetrisEngine();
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

  void _onStartResume() {
    if (_gameEngine.isGameOver) {
      resetGame();
    } else if (_gameEngine.isPaused) {
      startGame();
    } else {
      pauseGame();
    }
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return Column(
          mainAxisSize: MainAxisSize.max, // 使用最大可用空间
          children: [
            // 使用抽取的GameControlBar组件
            // GameControlBar(
            //   isGameOver: _gameEngine.isGameOver,
            //   isPaused: _gameEngine.isPaused,
            //   onStartResumePressed: _onStartResume,
            //   onResetPressed: resetGame,
            // ),

            // 使用抽取的GameStatsPanel组件
            // GameStatsPanel(
            //   score: _gameEngine.score,
            //   lines: _gameEngine.lines,
            //   level: _gameEngine.level,
            //   nextPiecePreview:
            //       NextPiecePreview(nextPiece: _gameEngine.nextPiece),
            // ),
            const SizedBox(height: 8),

            // 直接使用GameArea组件，它现在已经支持宽度和高度自适应
            Expanded(
              child: GameArea(
                gameEngine: _gameEngine,
                focusNode: _focusNode,
                isPaused: _gameEngine.isPaused,
                isGameOver: _gameEngine.isGameOver,
                onRequestFocus: _requestFocus,
                onKeyPress: _gameEngine.handleKeyPress,
                onStartGame: startGame,
                onPauseGame: pauseGame,
              ),
            ),

            // 使用抽取的ControlButtonsPanel组件
            ControlButtonsPanel(
              isPaused: _gameEngine.isPaused,
              isGameOver: _gameEngine.isGameOver,
              onKeyPress: _gameEngine.handleKeyPress,
              onStartResumePressed: _onStartResume,
              onResetPressed: resetGame,
            )
          ],
        );
      },
    );
  }

  void _showGameOverDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => GameOverDialog(
        score: _gameEngine.score,
        lines: _gameEngine.lines,
        level: _gameEngine.level,
        onRestartPressed: () {
          Navigator.of(context).pop();
          resetGame();
        },
        onBackPressed: () {
          Navigator.of(context).pop();
          Navigator.of(context).pop();
        },
      ),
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
}
