import 'package:flame/components.dart';
import 'package:flame/collisions.dart';
import 'package:flutter/material.dart';
import '../ai_runner_game.dart';
import 'player.dart';

class CollectibleComponent extends PositionComponent with HasGameRef<AIRunnerGame>, CollisionCallbacks {
  final int lane;
  final double initialSpeed;

  CollectibleComponent({required this.lane, required this.initialSpeed});

  @override
  Future<void> onLoad() async {
    size = Vector2(40, 40);
    anchor = Anchor.center;
    double startX = (gameRef.size.x / 2) + (lane * 110.0);
    position = Vector2(startX, -50);
    add(CircleHitbox());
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
    final paint = Paint()..color = Colors.amber;
    canvas.drawCircle(Offset(size.x / 2, size.y / 2), size.x / 2, paint);
  }

  @override
  void onCollisionStart(Set<Vector2> intersectionPoints, PositionComponent other) {
    if (other is PlayerComponent) {
      gameRef.handleCoinCollection();
      removeFromParent();
    }
    super.onCollisionStart(intersectionPoints, other);
  }
}