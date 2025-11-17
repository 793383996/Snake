import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:math';

// 定义方块类型
enum TetrominoType {
  I, // 直线
  O, // 方块
  T, // T形
  S, // S形
  Z, // Z形
  J, // J形
  L, // L形
}

// 定义方块形状
class Tetromino {
  final TetrominoType type;
  final List<List<int>> shape;
  final Color color;

  Tetromino(this.type, this.shape, this.color);

  // 获取所有类型的方块
  static List<Tetromino> getAll() {
    return [
      // I形
      Tetromino(
        TetrominoType.I,
        [
          [0, 0, 0, 0],
          [1, 1, 1, 1],
          [0, 0, 0, 0],
          [0, 0, 0, 0],
        ],
        Colors.cyanAccent,
      ),
      // O形
      Tetromino(
        TetrominoType.O,
        [
          [1, 1],
          [1, 1],
        ],
        Colors.yellowAccent,
      ),
      // T形
      Tetromino(
        TetrominoType.T,
        [
          [0, 1, 0],
          [1, 1, 1],
          [0, 0, 0],
        ],
        Colors.purpleAccent,
      ),
      // S形
      Tetromino(
        TetrominoType.S,
        [
          [0, 1, 1],
          [1, 1, 0],
          [0, 0, 0],
        ],
        Colors.greenAccent,
      ),
      // Z形
      Tetromino(
        TetrominoType.Z,
        [
          [1, 1, 0],
          [0, 1, 1],
          [0, 0, 0],
        ],
        Colors.redAccent,
      ),
      // J形
      Tetromino(
        TetrominoType.J,
        [
          [1, 0, 0],
          [1, 1, 1],
          [0, 0, 0],
        ],
        Colors.blueAccent,
      ),
      // L形
      Tetromino(
        TetrominoType.L,
        [
          [0, 0, 1],
          [1, 1, 1],
          [0, 0, 0],
        ],
        Colors.orangeAccent,
      ),
    ];
  }

  // 旋转方块
  Tetromino rotate() {
    final n = shape.length;
    final rotated = List.generate(n, (i) => List.generate(n, (j) => 0));

    for (int i = 0; i < n; i++) {
      for (int j = 0; j < n; j++) {
        rotated[j][n - 1 - i] = shape[i][j];
      }
    }

    return Tetromino(type, rotated, color);
  }
}

class TetrisGameEngine extends FlameGame with ChangeNotifier {
  final Random _random = Random();
  static const int _boardWidth = 10;
  static const int _boardHeight = 20;
  static const double _cellSize = 25.0;

  List<List<int>> _board = [];
  Tetromino? _currentPiece;
  Tetromino? _nextPiece;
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
  Tetromino? get nextPiece => _nextPiece;

  @override
  Future<void> onLoad() async {
    super.onLoad();
    _initializeGame();
  }

  void _initializeGame() {
    // 初始化游戏板
    _board = List.generate(
      _boardHeight,
      (i) => List.generate(_boardWidth, (j) => 0),
    );

    // 创建第一个方块
    _spawnPiece();
  }

  void _spawnPiece() {
    _nextPiece ??= _getRandomPiece();

    _currentPiece = _nextPiece;
    _nextPiece = _getRandomPiece();

    // 将新方块放在顶部中间
    _currentX = (_boardWidth - _currentPiece!.shape.length) ~/ 2;
    _currentY = 0;

    // 检查游戏是否结束
    if (_checkCollision(_currentX, _currentY, _currentPiece!.shape)) {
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

  bool _checkCollision(int x, int y, List<List<int>> shape) {
    for (int row = 0; row < shape.length; row++) {
      for (int col = 0; col < shape[row].length; col++) {
        if (shape[row][col] != 0) {
          final newX = x + col;
          final newY = y + row;

          // 检查边界
          if (newX < 0 || newX >= _boardWidth || newY >= _boardHeight) {
            return true;
          }

          // 检查与已有方块的碰撞
          if (newY >= 0 && _board[newY][newX] != 0) {
            return true;
          }
        }
      }
    }
    return false;
  }

  void _moveDown() {
    if (!_checkCollision(_currentX, _currentY + 1, _currentPiece!.shape)) {
      _currentY++;
    } else {
      _lockPiece();
    }
  }

  void _lockPiece() {
    // 将当前方块固定到游戏板上
    for (int row = 0; row < _currentPiece!.shape.length; row++) {
      for (int col = 0; col < _currentPiece!.shape[row].length; col++) {
        if (_currentPiece!.shape[row][col] != 0) {
          final boardY = _currentY + row;
          final boardX = _currentX + col;

          if (boardY >= 0) {
            _board[boardY][boardX] = _currentPiece!.type.index + 1;
          }
        }
      }
    }

    // 检查并清除完整的行
    _clearLines();

    // 生成新方块
    _spawnPiece();
  }

  void _clearLines() {
    int linesCleared = 0;

    for (int row = _boardHeight - 1; row >= 0; row--) {
      if (_board[row].every((cell) => cell != 0)) {
        _board.removeAt(row);
        _board.insert(0, List.generate(_boardWidth, (j) => 0));
        linesCleared++;
        row++; // 重新检查当前行
      }
    }

    if (linesCleared > 0) {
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
    }
  }

  void _moveLeft() {
    if (!_checkCollision(_currentX - 1, _currentY, _currentPiece!.shape)) {
      _currentX--;
    }
  }

  void _moveRight() {
    if (!_checkCollision(_currentX + 1, _currentY, _currentPiece!.shape)) {
      _currentX++;
    }
  }

  void _rotatePiece() {
    final rotated = _currentPiece!.rotate();
    if (!_checkCollision(_currentX, _currentY, rotated.shape)) {
      _currentPiece = rotated;
    }
  }

  void _hardDrop() {
    while (!_checkCollision(_currentX, _currentY + 1, _currentPiece!.shape)) {
      _currentY++;
      _score += 2; // 硬降奖励分数
    }
    _lockPiece();
  }

  void reset() {
    _board = List.generate(
      _boardHeight,
      (i) => List.generate(_boardWidth, (j) => 0),
    );
    _score = 0;
    _lines = 0;
    _level = 1;
    _dropTime = 0.0;
    _dropInterval = 1.0;
    _isGameOver = false;
    _isPaused = false;
    _currentPiece = null;
    _nextPiece = null;
    _spawnPiece();
    resumeEngine();
    notifyListeners();
  }

  @override
  void pauseEngine() {
    _isPaused = true;
    notifyListeners();
  }

  @override
  void resumeEngine() {
    _isPaused = false;
    notifyListeners();
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);

    if (size.x == 0 || size.y == 0) return;

    // 计算游戏区域大小和位置
    const boardWidth = _boardWidth * _cellSize;
    const boardHeight = _boardHeight * _cellSize;
    final offsetX = (size.x - boardWidth) / 2;
    final offsetY = (size.y - boardHeight) / 2;

    // 绘制背景 - 使用更明亮的背景色
    final backgroundPaint = Paint()..color = const Color(0xFFE8F4F8);
    canvas.drawRect(Offset.zero & size.toSize(), backgroundPaint);

    // 绘制游戏板边框 - 使用更明亮的边框
    final borderPaint = Paint()
      ..color =
          Colors.blue.withValues(alpha: 0.9) // 与game_renderer.dart保持一致的边框不透明度
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    canvas.drawRect(
      Rect.fromLTWH(offsetX, offsetY, boardWidth, boardHeight),
      borderPaint,
    );

    // 绘制游戏板背景
    final boardBackgroundPaint = Paint()..color = const Color(0xFFF5F9FC);
    canvas.drawRect(
      Rect.fromLTWH(offsetX, offsetY, boardWidth, boardHeight),
      boardBackgroundPaint,
    );

    // 绘制游戏板
    for (int row = 0; row < _boardHeight; row++) {
      for (int col = 0; col < _boardWidth; col++) {
        if (_board[row][col] != 0) {
          final cellPaint = Paint()..color = _getCellColor(_board[row][col]);
          canvas.drawRect(
            Rect.fromLTWH(
              offsetX + col * _cellSize,
              offsetY + row * _cellSize,
              _cellSize - 1,
              _cellSize - 1,
            ),
            cellPaint,
          );
        }
      }
    }

    // 绘制当前方块
    if (_currentPiece != null) {
      for (int row = 0; row < _currentPiece!.shape.length; row++) {
        for (int col = 0; col < _currentPiece!.shape[row].length; col++) {
          if (_currentPiece!.shape[row][col] != 0) {
            final cellPaint = Paint()..color = _currentPiece!.color;
            canvas.drawRect(
              Rect.fromLTWH(
                offsetX + (_currentX + col) * _cellSize,
                offsetY + (_currentY + row) * _cellSize,
                _cellSize - 1,
                _cellSize - 1,
              ),
              cellPaint,
            );
          }
        }
      }
    }

    // 绘制游戏信息 - 使用更明亮的文字样式
    const textStyle = TextStyle(
      color: Color(0xFF1565C0), // 深蓝色文字
      fontSize: 20,
      fontWeight: FontWeight.bold,
    );

    // 分数
    final scoreText = TextSpan(text: '分数: $_score', style: textStyle);
    final scorePainter = TextPainter(
      text: scoreText,
      textDirection: TextDirection.ltr,
    );
    scorePainter.layout();
    scorePainter.paint(canvas, const Offset(10, 10));

    // 行数
    final linesText = TextSpan(text: '行数: $_lines', style: textStyle);
    final linesPainter = TextPainter(
      text: linesText,
      textDirection: TextDirection.ltr,
    );
    linesPainter.layout();
    linesPainter.paint(canvas, const Offset(10, 40));

    // 等级
    final levelText = TextSpan(text: '等级: $_level', style: textStyle);
    final levelPainter = TextPainter(
      text: levelText,
      textDirection: TextDirection.ltr,
    );
    levelPainter.layout();
    levelPainter.paint(canvas, const Offset(10, 70));

    // 下一个方块预览
    if (_nextPiece != null) {
      const nextText = TextSpan(text: '下一个:', style: textStyle);
      final nextPainter = TextPainter(
        text: nextText,
        textDirection: TextDirection.ltr,
      );
      nextPainter.layout();
      nextPainter.paint(canvas, const Offset(10, 110));

      // 绘制下一个方块
      const previewSize = _cellSize * 0.7;
      const previewOffsetX = 10;
      const previewOffsetY = 140;

      for (int row = 0; row < _nextPiece!.shape.length; row++) {
        for (int col = 0; col < _nextPiece!.shape[row].length; col++) {
          if (_nextPiece!.shape[row][col] != 0) {
            final cellPaint = Paint()..color = _nextPiece!.color;
            canvas.drawRect(
              Rect.fromLTWH(
                previewOffsetX + col * previewSize,
                previewOffsetY + row * previewSize,
                previewSize - 1,
                previewSize - 1,
              ),
              cellPaint,
            );
          }
        }
      }
    }

    // 暂停提示
    if (_isPaused && !_isGameOver) {
      const pausedText = TextSpan(
        text: '游戏暂停\n点击继续',
        style: TextStyle(
          color: Colors.yellow,
          fontSize: 24,
          fontWeight: FontWeight.bold,
        ),
      );
      final pausedPainter = TextPainter(
        text: pausedText,
        textDirection: TextDirection.ltr,
        textAlign: TextAlign.center,
      );
      pausedPainter.layout();
      pausedPainter.paint(
        canvas,
        Offset(
          (size.x - pausedPainter.width) / 2,
          (size.y - pausedPainter.height) / 2,
        ),
      );
    }
  }

  Color _getCellColor(int cellType) {
    switch (cellType) {
      case 1: // I
        return Colors.cyan;
      case 2: // O
        return Colors.yellow;
      case 3: // T
        return Colors.purple;
      case 4: // S
        return Colors.green;
      case 5: // Z
        return Colors.red;
      case 6: // J
        return Colors.blue;
      case 7: // L
        return Colors.orange;
      default:
        return Colors.white;
    }
  }
}
