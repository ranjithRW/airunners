import 'package:flame/components.dart';
import 'package:flame/collisions.dart';
import 'package:flutter/material.dart';
import '../ai_runner_game.dart';
import 'player.dart';

class ObstacleComponent extends PositionComponent with HasGameRef<AIRunnerGame>, CollisionCallbacks {
  final int lane;
  final double initialSpeed;

  ObstacleComponent({required this.lane, required this.initialSpeed});

  @override
  Future<void> onLoad() async {
    size = Vector2(65, 65);
    anchor = Anchor.center;
    double startX = (gameRef.size.x / 2) + (lane * 110.0);
    position = Vector2(startX, -50);
    add(RectangleHitbox());
  }

  @override
  void update(double dt) {
    super.update(dt);
    position.y += initialSpeed * dt;
    if (position.y > gameRef.size.y + 50) {
      removeFromParent();
    }
  }

  @override
  void render(Canvas canvas) {
    final paint = Paint()
      ..shader = const LinearGradient(
        colors: [Colors.redAccent, Colors.deepOrange],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ).createShader(Rect.fromLTWH(0, 0, size.x, size.y));

    canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(0, 0, size.x, size.y), const Radius.circular(12)), paint);
  }

  @override
  void onCollisionStart(Set<Vector2> intersectionPoints, PositionComponent other) {
    if (other is PlayerComponent) {
      gameRef.handleCollisionWithObstacle();
    }
    super.onCollisionStart(intersectionPoints, other);
  }
}