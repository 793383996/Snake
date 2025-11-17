import 'dart:math';
import 'package:flutter/material.dart';
import 'game_engine.dart';
import 'game_board.dart';
import 'tetromino.dart';

/// 游戏渲染器类，继承自CustomPainter
///
/// 主要负责游戏的视觉渲染工作，包括：
/// 1. 绘制游戏背景和边框
/// 2. 渲染游戏板上已锁定的方块
/// 3. 绘制当前活动的方块
/// 4. 显示游戏信息（分数、行数、等级）
/// 5. 渲染下一个方块预览
/// 6. 显示暂停提示和游戏结束画面
class GameRenderer extends CustomPainter {
  final TetrisEngine engine;

  GameRenderer({required this.engine});

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width == 0 || size.height == 0) return;

    // 动态计算单元格大小，确保游戏板在容器中合适显示
    // 考虑游戏板的宽高比和可用空间
    final availableWidth = size.width * 0.9; // 留出10%的边距
    final availableHeight = size.height * 0.9; // 留出10%的边距

    // 根据可用宽度计算单元格大小
    final cellSizeByWidth = availableWidth / GameBoard.width;
    // 根据可用高度计算单元格大小
    final cellSizeByHeight = availableHeight / GameBoard.height;

    // 选择较小的那个值，确保游戏板完全在容器内
    final cellSize = min(cellSizeByWidth, cellSizeByHeight);

    // 计算游戏区域大小和位置
    final boardWidth = GameBoard.width * cellSize;
    final boardHeight = GameBoard.height * cellSize;
    final offsetX = (size.width - boardWidth) / 2;
    final offsetY = (size.height - boardHeight) / 2;

    // 绘制背景 - 使用更明亮的背景色
    final backgroundPaint = Paint()..color = const Color(0xFFE8F4F8);
    canvas.drawRect(Offset.zero & size, backgroundPaint);

    // 绘制游戏板边框 - 使用半透明边框增强视觉效果
    final borderPaint = Paint()
      ..color = Colors.blue.withValues(alpha: 0.9) // 稍微增加不透明度使其更明显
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
    for (int row = 0; row < GameBoard.height; row++) {
      for (int col = 0; col < GameBoard.width; col++) {
        if (engine.board.board[row][col] != 0) {
          final cellPaint = Paint()
            ..color = engine.board.getCellColor(engine.board.board[row][col]);
          canvas.drawRect(
            Rect.fromLTWH(
              offsetX + col * cellSize,
              offsetY + row * cellSize,
              cellSize - 1,
              cellSize - 1,
            ),
            cellPaint,
          );
        }
      }
    }

    // 绘制当前方块
    final currentPieceInfo = engine.getCurrentPieceInfo();
    final currentX = currentPieceInfo['x'] as int;
    final currentY = currentPieceInfo['y'] as int;
    final currentPiece = currentPieceInfo['piece'] as Tetromino;

    for (int row = 0; row < currentPiece.shape.length; row++) {
      for (int col = 0; col < currentPiece.shape[row].length; col++) {
        if (currentPiece.shape[row][col] != 0) {
          final cellPaint = Paint()..color = currentPiece.color;
          canvas.drawRect(
            Rect.fromLTWH(
              offsetX + (currentX + col) * cellSize,
              offsetY + (currentY + row) * cellSize,
              cellSize - 1,
              cellSize - 1,
            ),
            cellPaint,
          );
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
    final scoreText = TextSpan(text: '分数: ${engine.score}', style: textStyle);
    final scorePainter = TextPainter(
      text: scoreText,
      textDirection: TextDirection.ltr,
    );
    scorePainter.layout();
    scorePainter.paint(canvas, const Offset(10, 10));

    // 行数
    final linesText = TextSpan(text: '行数: ${engine.lines}', style: textStyle);
    final linesPainter = TextPainter(
      text: linesText,
      textDirection: TextDirection.ltr,
    );
    linesPainter.layout();
    linesPainter.paint(canvas, const Offset(10, 40));

    // 等级
    final levelText = TextSpan(text: '等级: ${engine.level}', style: textStyle);
    final levelPainter = TextPainter(
      text: levelText,
      textDirection: TextDirection.ltr,
    );
    levelPainter.layout();
    levelPainter.paint(canvas, const Offset(10, 70));

    // 下一个方块预览
    // 绘制下一个方块预览
    const nextText = TextSpan(text: '下一个:', style: textStyle);
    final nextPainter = TextPainter(
      text: nextText,
      textDirection: TextDirection.ltr,
    );
    nextPainter.layout();
    nextPainter.paint(canvas, const Offset(10, 110));

    // 绘制下一个方块
    final previewSize = cellSize * 0.7;
    const previewOffsetX = 10;
    const previewOffsetY = 140;

    for (int row = 0; row < engine.nextPiece.shape.length; row++) {
      for (int col = 0; col < engine.nextPiece.shape[row].length; col++) {
        if (engine.nextPiece.shape[row][col] != 0) {
          final cellPaint = Paint()..color = engine.nextPiece.color;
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

    // 暂停提示
    if (engine.isPaused && !engine.isGameOver) {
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
          (size.width - pausedPainter.width) / 2,
          (size.height - pausedPainter.height) / 2,
        ),
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return true;
  }
}
