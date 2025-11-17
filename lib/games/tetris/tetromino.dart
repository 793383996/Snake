import 'package:flutter/material.dart';

/// 俄罗斯方块类型枚举，定义了7种标准方块类型
///
/// I - 长条方块
/// O - 方形方块
/// T - T形方块
/// S - S形方块
/// Z - Z形方块
/// J - J形方块
/// L - L形方块
enum TetrominoType {
  I, // 直线
  O, // 方块
  T, // T形
  S, // S形
  Z, // Z形
  J, // J形
  L, // L形
}

/// 方块类，封装了俄罗斯方块的形状、颜色和旋转逻辑
///
/// 主要功能：
/// 1. 定义不同类型方块的形状矩阵
/// 2. 提供方块颜色配置
/// 3. 实现方块旋转功能
/// 4. 提供获取所有方块类型的静态方法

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
