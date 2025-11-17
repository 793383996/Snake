import 'package:flutter/material.dart';
import '../tetromino.dart';

/// 下一个方块预览组件
class NextPiecePreview extends StatelessWidget {
  final Tetromino? nextPiece;

  const NextPiecePreview({super.key, required this.nextPiece});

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

/// 下一个方块绘制器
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