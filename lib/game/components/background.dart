import 'package:flame/components.dart';
import 'package:flutter/material.dart';
import '../ai_runner_game.dart';

class BackgroundComponent extends PositionComponent with HasGameRef<AIRunnerGame> {
  @override
  void render(Canvas canvas) {
    // Dynamic procedural biome styling block layout
    final rect = Rect.fromLTWH(0, 0, gameRef.size.x, gameRef.size.y);
    final backgroundPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Colors.indigo.v900, Colors.purple.shade900, Colors.black],
      ).createShader(rect);
    canvas.drawRect(rect, backgroundPaint);

    // Dynamic 3-lane alignment markings
    final trackPaint = Paint()..color = Colors.white10;
    double midX = gameRef.size.x / 2;
    canvas.drawRect(Rect.fromLTWH(midX - 165, 0, 330, gameRef.size.y), trackPaint);
    
    final linePaint = Paint()
      ..color = Colors.white30
      ..strokeWidth = 3;
    canvas.drawLine(Offset(midX - 55, 0), Offset(midX - 55, gameRef.size.y), linePaint);
    canvas.drawLine(Offset(midX + 55, 0), Offset(midX + 55, gameRef.size.y), linePaint);
  }
}

extension on Color {
  Color get v900 => Colors.indigo[900]!;
}