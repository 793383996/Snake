import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flame/game.dart';
import 'tetromino.dart';
import 'game_board.dart';
import 'game_renderer.dart';

/// 俄罗斯方块游戏引擎类，继承自FlameGame并混入ChangeNotifier
///
/// 核心功能包括：
/// 1. 游戏状态管理（分数、等级、行数等）
/// 2. 方块生成、移动和旋转控制
/// 3. 游戏主循环更新和时间控制
/// 4. 键盘事件处理
/// 5. 游戏结束和重置功能
/// 6. 通过通知机制更新UI
class TetrisEngine extends FlameGame with ChangeNotifier {
  final Random _random = Random();
  final GameBoard _board = GameBoard();
  Tetromino _currentPiece = Tetromino.getAll()[0]; // 默认初始化为第一个方块类型
  Tetromino _nextPiece = Tetromino.getAll()[0]; // 默认初始化为第一个方块类型
  int _currentX = 0;
  int _currentY = 0;
  int _score = 0;
  int _lines = 0;
  int _level = 1;
  bool _isPaused = false;
  bool _isGameOver = false;

  double _dropTime = 0.0;
  double _dropInterval = 1.0; // 初始下落间隔

  // 游戏结束回调
  VoidCallback? onGameOver;

  bool get isPaused => _isPaused;
  bool get isGameOver => _isGameOver;
  int get score => _score;
  int get lines => _lines;
  int get level => _level;
  Tetromino get nextPiece => _nextPiece;
  GameBoard get board => _board;

  @override
  Future<void> onLoad() async {
    super.onLoad();
    _initializeGame();
  }

  void _initializeGame() {
    // 创建第一个方块
    _spawnPiece();
  }

  void _spawnPiece() {
    _nextPiece = _getRandomPiece();

    _currentPiece = _nextPiece;
    _nextPiece = _getRandomPiece();

    // 将新方块放在顶部中间
    _currentX = (GameBoard.width - _currentPiece.shape.length) ~/ 2;
    _currentY = 0;

    // 检查游戏是否结束
    if (_board.checkCollision(_currentX, _currentY, _currentPiece.shape)) {
      _isGameOver = true;
      pauseEngine();
      notifyListeners();
      // 调用游戏结束回调
      onGameOver?.call();
    }
  }

  Tetromino _getRandomPiece() {
    final pieces = Tetromino.getAll();
    return pieces[_random.nextInt(pieces.length)];
  }

  @override
  void update(double dt) {
    super.update(dt);
    if (_isPaused || _isGameOver) return;

    _dropTime += dt;
    if (_dropTime >= _dropInterval) {
      _dropTime = 0.0;
      _moveDown();
    }
  }

  void _moveDown() {
    if (!_board.checkCollision(_currentX, _currentY + 1, _currentPiece.shape)) {
      _currentY++;
    } else {
      _lockPiece();
    }
  }

  void _lockPiece() {
    // 将当前方块固定到游戏板上
    _board.lockPiece(_currentX, _currentY, _currentPiece);

    // 检查并清除完整的行
    final linesCleared = _board.clearLines();
    if (linesCleared > 0) {
      _updateScoreAndLevel(linesCleared);
    }

    // 生成新方块
    _spawnPiece();
  }

  void _updateScoreAndLevel(int linesCleared) {
    _lines += linesCleared;

    // 计算分数
    switch (linesCleared) {
      case 1:
        _score += 100 * _level;
        break;
      case 2:
        _score += 300 * _level;
        break;
      case 3:
        _score += 500 * _level;
        break;
      case 4:
        _score += 800 * _level;
        break;
    }

    // 更新等级
    _level = 1 + (_lines ~/ 10);

    // 更新下落速度
    _dropInterval = max(0.1, 1.0 - (_level - 1) * 0.1);

    // 通知UI更新
    notifyListeners();
  }

  /// 处理键盘按键事件
  void handleKeyPress(LogicalKeyboardKey key) {
    if (_isGameOver) {
      // 游戏结束时不处理按键，由UI处理
      return;
    }

    // 不检查暂停状态，允许在暂停时处理按键（为下次开始做准备）
    switch (key) {
      case LogicalKeyboardKey.arrowLeft:
      case LogicalKeyboardKey.keyA:
        if (!_isPaused) _moveLeft();
        break;
      case LogicalKeyboardKey.arrowRight:
      case LogicalKeyboardKey.keyD:
        if (!_isPaused) _moveRight();
        break;
      case LogicalKeyboardKey.arrowDown:
      case LogicalKeyboardKey.keyS:
        if (!_isPaused) _moveDown();
        break;
      case LogicalKeyboardKey.arrowUp:
      case LogicalKeyboardKey.keyW:
        if (!_isPaused) _rotatePiece();
        break;
      case LogicalKeyboardKey.space:
        // 空格键快速下落
        if (!_isPaused) _hardDrop();
        break;
      case LogicalKeyboardKey.keyP:
        // P键暂停/继续游戏
        if (_isPaused) {
          resumeEngine();
        } else {
          pauseEngine();
        }
        break;
    }
  }

  void _moveLeft() {
    if (!_board.checkCollision(_currentX - 1, _currentY, _currentPiece.shape)) {
      _currentX--;
    }
  }

  void _moveRight() {
    if (!_board.checkCollision(_currentX + 1, _currentY, _currentPiece.shape)) {
      _currentX++;
    }
  }

  void _rotatePiece() {
    final rotated = _currentPiece.rotate();
    if (!_board.checkCollision(_currentX, _currentY, rotated.shape)) {
      _currentPiece = rotated;
    }
  }

  void _hardDrop() {
    while (
        !_board.checkCollision(_currentX, _currentY + 1, _currentPiece.shape)) {
      _currentY++;
      _score += 2; // 硬降奖励分数
    }
    _lockPiece();
  }

  void reset() {
    _board.reset();
    _score = 0;
    _lines = 0;
    _level = 1;
    _dropTime = 0.0;
    _dropInterval = 1.0;
    _isGameOver = false;
    _isPaused = false;
    _spawnPiece();
    notifyListeners();
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);
    // 使用GameRenderer进行实际渲染
    final renderer = GameRenderer(engine: this);
    // 将Vector2类型的size转换为Size类型
    final canvasSize = Size(size.x, size.y);
    renderer.paint(canvas, canvasSize);
  }

  @override
  void pauseEngine() {
    _isPaused = true;
    notifyListeners();
    super.pauseEngine();
  }

  @override
  void resumeEngine() {
    _isPaused = false;
    notifyListeners();
    super.resumeEngine();
  }

  @override
  void dispose() {
    // 确保在销毁时释放所有资源
    super.dispose();
  }

  /// 获取当前方块的位置和形状
  Map<String, dynamic> getCurrentPieceInfo() {
    return {
      'x': _currentX,
      'y': _currentY,
      'piece': _currentPiece,
    };
  }
}
