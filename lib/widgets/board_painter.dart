import 'dart:math';
import 'package:flutter/material.dart';
import '../data/deals_data.dart';

class BoardPainter extends CustomPainter {
  final int playerPosition;
  final bool isInRatRace;
  final int fastTrackPosition;

  BoardPainter({
    required this.playerPosition,
    required this.isInRatRace,
    required this.fastTrackPosition,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = min(size.width, size.height) * 0.38;

    // 外圈（快车道示意）
    final outerPaint = Paint()
      ..color = const Color(0xFF0D9488).withOpacity(0.15)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 28;
    canvas.drawCircle(center, radius + 22, outerPaint);

    // 内圈（老鼠赛跑）
    final innerPaint = Paint()
      ..color = const Color(0xFFF97316).withOpacity(0.2)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 36;
    canvas.drawCircle(center, radius, innerPaint);

    // 绘制老鼠赛跑格子
    final spaceCount = ratRaceBoard.length;
    for (int i = 0; i < spaceCount; i++) {
      final angle = -pi / 2 + (2 * pi * i / spaceCount);
      final x = center.dx + radius * cos(angle);
      final y = center.dy + radius * sin(angle);

      final space = ratRaceBoard[i];
      Color color;
      switch (space.type) {
        case BoardSpaceType.paycheck:
          color = Colors.green;
          break;
        case BoardSpaceType.opportunity:
          color = Colors.blue;
          break;
        case BoardSpaceType.market:
          color = Colors.purple;
          break;
        case BoardSpaceType.doodad:
          color = Colors.red.shade300;
          break;
        case BoardSpaceType.charity:
          color = Colors.teal;
          break;
        case BoardSpaceType.baby:
          color = Colors.pink;
          break;
        case BoardSpaceType.downsized:
          color = Colors.grey;
          break;
        default:
          color = Colors.orange;
      }

      final paint = Paint()..color = color;
      canvas.drawCircle(Offset(x, y), 11, paint);

      // 玩家位置高亮
      if (isInRatRace && i == playerPosition) {
        final highlight = Paint()
          ..color = Colors.yellow
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3;
        canvas.drawCircle(Offset(x, y), 15, highlight);
      }
    }

    // 中心文字
    final textPainter = TextPainter(
      text: TextSpan(
        text: isInRatRace ? '老鼠赛跑' : '快车道',
        style: TextStyle(
          color: isInRatRace ? Colors.orange.shade800 : Colors.teal.shade800,
          fontSize: 16,
          fontWeight: FontWeight.bold,
        ),
      ),
      textDirection: TextDirection.ltr,
    );
    textPainter.layout();
    textPainter.paint(
      canvas,
      Offset(center.dx - textPainter.width / 2, center.dy - textPainter.height / 2),
    );

    // 快车道玩家位置示意
    if (!isInRatRace) {
      final angle = -pi / 2 + (2 * pi * fastTrackPosition / 24);
      final x = center.dx + (radius + 22) * cos(angle);
      final y = center.dy + (radius + 22) * sin(angle);
      canvas.drawCircle(Offset(x, y), 10, Paint()..color = Colors.amber);
    }
  }

  @override
  bool shouldRepaint(covariant BoardPainter oldDelegate) {
    return oldDelegate.playerPosition != playerPosition ||
        oldDelegate.isInRatRace != isInRatRace ||
        oldDelegate.fastTrackPosition != fastTrackPosition;
  }
}
