import 'package:flutter/material.dart';

/// 游戏基础Widget抽象类
/// 所有游戏都应该继承这个类
abstract class BaseGameWidget extends StatefulWidget {
  const BaseGameWidget({super.key});
  
  @override
  State<BaseGameWidget> createState();
}

abstract class BaseGameState<T extends BaseGameWidget> extends State<T> {
  /// 游戏是否正在运行
  bool _isPlaying = false;
  
  bool get isPlaying => _isPlaying;
  
  /// 开始游戏
  void startGame() {
    setState(() {
      _isPlaying = true;
    });
    onGameStart();
  }
  
  /// 暂停游戏
  void pauseGame() {
    setState(() {
      _isPlaying = false;
    });
    onGamePause();
  }
  
  /// 结束游戏
  void endGame() {
    setState(() {
      _isPlaying = false;
    });
    onGameEnd();
  }
  
  /// 游戏开始时的回调
  void onGameStart() {}
  
  /// 游戏暂停时的回调
  void onGamePause() {}
  
  /// 游戏结束时的回调
  void onGameEnd() {}
  
  /// 游戏结束时的回调（游戏引擎调用）
  void onGameOver() {
    endGame();
    onGameEnd();
  }
  
  /// 重置游戏
  void resetGame() {
    endGame();
    onGameReset();
  }
  
  /// 重置游戏时的回调
  void onGameReset() {}
}

