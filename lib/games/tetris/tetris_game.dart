// 保持向后兼容性的文件
// 导入新的架构文件并重新导出主要组件
import 'tetris.dart';
import 'dart:ui'; // 导入Canvas类

// 重新导出TetrisGameWidget以保持向后兼容性
export 'tetris_game_page.dart' show TetrisGameWidget;

// 为了保持完全兼容，创建旧的TetrisGameEngine类，它将使用新的TetrisEngine
import 'package:flame/game.dart';
import 'package:flutter/foundation.dart'; // 导入ChangeNotifier
import 'package:flutter/services.dart';
// game_engine.dart 已通过 tetris.dart 导入 // 正确导入TetrisEngine

class TetrisGameEngine extends FlameGame with ChangeNotifier {
  // 使用新的TetrisEngine作为内部实现
  final TetrisEngine _engine = TetrisEngine();

  // 构造函数
  TetrisGameEngine() {
    // 转发监听器
    _engine.addListener(notifyListeners);
  }

  // 游戏结束回调
  VoidCallback? onGameOver;

  // 属性访问器
  bool get isPaused => _engine.isPaused;
  bool get isGameOver => _engine.isGameOver;
  int get score => _engine.score;
  int get lines => _engine.lines;
  int get level => _engine.level;
  Tetromino? get nextPiece => _engine.nextPiece;

  @override
  Future<void> onLoad() async {
    super.onLoad();
    // 设置游戏结束回调
    _engine.onGameOver = onGameOver;
    await _engine.onLoad();
  }

  // 处理键盘事件
  void handleKeyPress(LogicalKeyboardKey key) {
    _engine.handleKeyPress(key);
  }

  // 重置游戏
  void reset() {
    _engine.reset();
  }

  @override
  void pauseEngine() {
    _engine.pauseEngine();
  }

  @override
  void resumeEngine() {
    _engine.resumeEngine();
  }

  @override
  void update(double dt) {
    super.update(dt);
    _engine.update(dt);
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);
    _engine.render(canvas);
  }

  @override
  void dispose() {
    _engine.removeListener(notifyListeners);
    super.dispose();
  }
}
