import 'package:flame/game.dart';
import 'package:flame/components.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:math';

class SnakeGameEngine extends FlameGame {
  final Random _random = Random();
  Vector2? _foodPosition;
  List<Vector2> _snakeBody = [];
  Vector2 _direction = Vector2(1, 0);
  double _cellSize = 20.0;
  int _score = 0;
  bool _isPaused = false;
  
  bool get isPaused => _isPaused;
  
  @override
  Future<void> onLoad() async {
    super.onLoad();
    _initializeGame();
  }
  
  void _initializeGame() {
    if (size.x == 0 || size.y == 0) {
      // 如果size还未初始化，延迟初始化
      return;
    }
    final gridWidth = (size.x / _cellSize).floor();
    final gridHeight = (size.y / _cellSize).floor();
    
    // 初始化蛇的位置（中心位置）
    final startX = (gridWidth / 2).floor();
    final startY = (gridHeight / 2).floor();
    _snakeBody = [
      Vector2(startX * _cellSize, startY * _cellSize),
    ];
    
    _spawnFood();
  }
  
  @override
  void onGameResize(Vector2 size) {
    super.onGameResize(size);
    if (_snakeBody.isEmpty) {
      _initializeGame();
    }
  }
  
  void _spawnFood() {
    if (size.x == 0 || size.y == 0) return;
    final gridWidth = (size.x / _cellSize).floor();
    final gridHeight = (size.y / _cellSize).floor();
    
    if (gridWidth <= 0 || gridHeight <= 0) return;
    
    int foodX, foodY;
    int attempts = 0;
    do {
      foodX = _random.nextInt(gridWidth);
      foodY = _random.nextInt(gridHeight);
      attempts++;
      if (attempts > 100) break; // 防止无限循环
    } while (_snakeBody.any((segment) =>
        (segment.x / _cellSize).floor() == foodX &&
        (segment.y / _cellSize).floor() == foodY));
    
    _foodPosition = Vector2(foodX * _cellSize, foodY * _cellSize);
  }
  
  double _accumulatedTime = 0.0;
  static const double _updateInterval = 0.15; // 每0.15秒更新一次
  
  @override
  void update(double dt) {
    super.update(dt);
    if (_isPaused) return; // 如果暂停，不更新游戏逻辑
    _accumulatedTime += dt;
    _updateSnake();
  }
  
  void _updateSnake() {
    if (_snakeBody.isEmpty || size.x == 0 || size.y == 0) return;
    
    // 控制更新频率 - 使用累积时间
    if (_accumulatedTime < _updateInterval) {
      return;
    }
    _accumulatedTime = 0.0; // 重置累积时间
    
    final head = _snakeBody.first;
    final newHead = head + _direction * _cellSize;
    
    // 检查碰撞
    if (_checkCollision(newHead)) {
      reset();
      return;
    }
    
    _snakeBody.insert(0, newHead);
    
    // 检查是否吃到食物
    if (_foodPosition != null &&
        (newHead.x / _cellSize).floor() == (_foodPosition!.x / _cellSize).floor() &&
        (newHead.y / _cellSize).floor() == (_foodPosition!.y / _cellSize).floor()) {
      _score++;
      _spawnFood();
    } else {
      _snakeBody.removeLast();
    }
  }
  
  bool _checkCollision(Vector2 head) {
    // 检查墙壁碰撞
    if (head.x < 0 || head.x >= size.x || head.y < 0 || head.y >= size.y) {
      return true;
    }
    
    // 检查自身碰撞
    for (int i = 1; i < _snakeBody.length; i++) {
      if (head.distanceTo(_snakeBody[i]) < _cellSize * 0.5) {
        return true;
      }
    }
    
    return false;
  }
  
  void changeDirection(Vector2 newDirection) {
    // 防止反向移动
    if (_direction.dot(newDirection) != -1) {
      _direction = newDirection;
    }
  }
  
  /// 处理键盘按键事件
  void handleKeyPress(LogicalKeyboardKey key) {
    // 调试输出（可以稍后移除）
    // print('Key pressed: ${key.keyLabel}');
    
    // 方向键控制 - 即使游戏暂停也允许改变方向（为下次开始做准备）
    if (key == LogicalKeyboardKey.arrowUp || key == LogicalKeyboardKey.keyW) {
      changeDirection(Vector2(0, -1)); // 向上
      // print('Direction changed: UP');
    } else if (key == LogicalKeyboardKey.arrowDown || key == LogicalKeyboardKey.keyS) {
      changeDirection(Vector2(0, 1)); // 向下
      // print('Direction changed: DOWN');
    } else if (key == LogicalKeyboardKey.arrowLeft || key == LogicalKeyboardKey.keyA) {
      changeDirection(Vector2(-1, 0)); // 向左
      // print('Direction changed: LEFT');
    } else if (key == LogicalKeyboardKey.arrowRight || key == LogicalKeyboardKey.keyD) {
      changeDirection(Vector2(1, 0)); // 向右
      // print('Direction changed: RIGHT');
    }
  }
  
  void reset() {
    _score = 0;
    _direction = Vector2(1, 0);
    _snakeBody.clear();
    _foodPosition = null;
    _accumulatedTime = 0.0;
    _isPaused = false;
    if (size.x > 0 && size.y > 0) {
      _initializeGame();
    }
  }
  
  void pauseEngine() {
    _isPaused = true;
  }
  
  void resumeEngine() {
    _isPaused = false;
  }
  
  int get score => _score;
  
  @override
  void render(Canvas canvas) {
    super.render(canvas);
    
    if (size.x == 0 || size.y == 0) return;
    
    // 绘制背景
    final backgroundPaint = Paint()..color = const Color(0xFF1a1a2e);
    canvas.drawRect(Offset.zero & size.toSize(), backgroundPaint);
    
    // 绘制网格
    final gridPaint = Paint()
      ..color = Colors.white.withOpacity(0.1)
      ..style = PaintingStyle.stroke;
    
    for (double x = 0; x < size.x; x += _cellSize) {
      canvas.drawLine(
        Offset(x, 0),
        Offset(x, size.y),
        gridPaint,
      );
    }
    
    for (double y = 0; y < size.y; y += _cellSize) {
      canvas.drawLine(
        Offset(0, y),
        Offset(size.x, y),
        gridPaint,
      );
    }
    
    // 绘制食物
    if (_foodPosition != null) {
      final foodPaint = Paint()..color = Colors.red;
      canvas.drawCircle(
        Offset(_foodPosition!.x + _cellSize / 2, _foodPosition!.y + _cellSize / 2),
        _cellSize / 2 - 2,
        foodPaint,
      );
    }
    
    // 绘制蛇
    final snakePaint = Paint()..color = Colors.green;
    for (int i = 0; i < _snakeBody.length; i++) {
      final segment = _snakeBody[i];
      final isHead = i == 0;
      
      if (isHead) {
        snakePaint.color = Colors.lightGreen;
      } else {
        snakePaint.color = Colors.green;
      }
      
      canvas.drawRect(
        Rect.fromLTWH(
          segment.x + 1,
          segment.y + 1,
          _cellSize - 2,
          _cellSize - 2,
        ),
        snakePaint,
      );
    }
    
    // 绘制分数
    final textStyle = TextStyle(
      color: Colors.white,
      fontSize: 24,
      fontWeight: FontWeight.bold,
    );
    final textSpan = TextSpan(text: '分数: $_score', style: textStyle);
    final textPainter = TextPainter(
      text: textSpan,
      textDirection: TextDirection.ltr,
    );
    textPainter.layout();
    textPainter.paint(canvas, const Offset(10, 10));
  }
}

