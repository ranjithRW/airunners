import 'dart:ui' as ui;
import 'package:flame/components.dart';
import 'package:flame/collisions.dart';
import 'package:flutter/material.dart';
import '../ai_runner_game.dart';

enum MovementState { running, jumping, sliding }

class PlayerComponent extends PositionComponent with HasGameRef<AIRunnerGame>, CollisionCallbacks {
  final ui.Image? characterImage;
  int currentLane = 0; // -1 = Left, 0 = Center, 1 = Right
  MovementState internalState = MovementState.running;

  double targetX = 0.0;
  double _verticalOffset = 0.0;
  double _jumpVelocity = 0.0;
  double _slideTimer = 0.0;

  final double laneWidth = 110.0;
  final double gravity = -1400.0;

  PlayerComponent({this.characterImage});

  @override
  Future<void> onLoad() async {
    size = Vector2(75, 110);
    anchor = Anchor.center;
    // Position fixed securely relative to lower horizon line matching view height metrics
    position = Vector2(gameRef.size.x / 2, gameRef.size.y - 160);
    targetX = position.x;
    add(RectangleHitbox());
  }

  void moveLane(int direction) {
    currentLane = (currentLane + direction).clamp(-1, 1);
    targetX = (gameRef.size.x / 2) + (currentLane * laneWidth);
  }

  void triggerJump() {
    if (internalState == MovementState.running) {
      internalState = MovementState.jumping;
      _jumpVelocity = 620.0;
    }
  }

  void triggerSlide() {
    if (internalState == MovementState.running) {
      internalState = MovementState.sliding;
      _slideTimer = 0.6;
      size = Vector2(75, 60); // Halven the collider cross section
    }
  }

  @override
  void update(double dt) {
    super.update(dt);

    // Linear tracking horizontal dampener 
    position.x = ui.lerpDouble(position.x, targetX, 18 * dt)!;

    // Vertical state mechanics integration
    if (internalState == MovementState.jumping) {
      _verticalOffset += _jumpVelocity * dt;
      _jumpVelocity += gravity * dt;
      if (_verticalOffset <= 0) {
        _verticalOffset = 0;
        internalState = MovementState.running;
      }
    } else if (internalState == MovementState.sliding) {
      _slideTimer -= dt;
      if (_slideTimer <= 0) {
        size = Vector2(75, 110);
        internalState = MovementState.running;
      }
    }

    // Set translation targets matching calculations
    position.y = (gameRef.size.y - 160) - _verticalOffset;
  }

  @override
  void render(Canvas canvas) {
    final rect = Rect.fromLTWH(0, 0, size.x, size.y);
    if (characterImage != null) {
      canvas.drawImageRect(
        characterImage!,
        Rect.fromLTWH(0, 0, characterImage!.width.toDouble(), characterImage!.height.toDouble()),
        rect,
        Paint(),
      );
    } else {
      // High performance Canvas primitive backup engine
      final paint = Paint()
        ..shader = ui.Gradient.linear(
          Offset.zero,
          Offset(0, size.y),
          [Colors.cyanAccent, Colors.blueAccent],
        );
      canvas.drawRRect(RRect.fromRectAndRadius(rect, const Radius.circular(16)), paint);
    }
  }
}