import 'package:flutter/material.dart';
import 'tetromino.dart';

/// 游戏板类，负责维护俄罗斯方块游戏的核心数据结构和逻辑
///
/// 主要功能包括：
/// 1. 维护游戏板的二维数组状态，存储已锁定的方块信息
/// 2. 提供方块锁定到游戏板的功能
/// 3. 检测并清除已满的行
/// 4. 管理方块颜色映射
/// 5. 提供碰撞检测功能
/// 6. 重置游戏板状态
class GameBoard {
  static const int width = 10;
  static const int height = 20;
  static const double cellSize = 25.0;

  List<List<int>> _board = [];

  GameBoard() {
    initialize();
  }

  void initialize() {
    _board = List.generate(
      height,
      (i) => List.generate(width, (j) => 0),
    );
  }

  // 检查碰撞
  bool checkCollision(int x, int y, List<List<int>> shape) {
    for (int row = 0; row < shape.length; row++) {
      for (int col = 0; col < shape[row].length; col++) {
        if (shape[row][col] != 0) {
          final newX = x + col;
          final newY = y + row;

          // 检查水平边界和底部边界
          if (newX < 0 || newX >= width || newY >= height) {
            return true;
          }

          // 检查与已有方块的碰撞，只在y坐标在游戏板范围内时检查
          if (newY >= 0) {
            // 确保newY在有效范围内（防止索引越界）
            if (newY < _board.length && newX < _board[newY].length) {
              if (_board[newY][newX] != 0) {
                return true;
              }
            }
          }
          // 注意：newY < 0 时不检测碰撞，允许方块部分在游戏板上方
        }
      }
    }
    return false;
  }

  // 锁定方块到游戏板
  void lockPiece(int x, int y, Tetromino piece) {
    for (int row = 0; row < piece.shape.length; row++) {
      for (int col = 0; col < piece.shape[row].length; col++) {
        if (piece.shape[row][col] != 0) {
          final boardY = y + row;
          final boardX = x + col;

          if (boardY >= 0) {
            _board[boardY][boardX] = piece.type.index + 1;
          }
        }
      }
    }
  }

  // 清除完整的行并返回清除的行数
  int clearLines() {
    int linesCleared = 0;

    for (int row = height - 1; row >= 0; row--) {
      if (_board[row].every((cell) => cell != 0)) {
        _board.removeAt(row);
        _board.insert(0, List.generate(width, (j) => 0));
        linesCleared++;
        row++; // 重新检查当前行
      }
    }

    return linesCleared;
  }

  // 获取单元格颜色
  Color getCellColor(int cellType) {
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

  // 获取游戏板数据
  List<List<int>> get board => _board;

  // 重置游戏板
  void reset() {
    initialize();
  }
}
