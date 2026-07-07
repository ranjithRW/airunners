import 'dart:ui' as ui;
import 'dart:io';
import 'dart:math';
import 'package:flame/game.dart';
import 'package:flame/components.dart';
import 'package:flame/events.dart'; // Crucial for DragStartInfo, DragUpdateInfo, etc.
import 'package:flutter/material.dart';

import 'components/background.dart';
import 'components/player.dart';
import 'components/obstacle.dart';
import 'components/collectible.dart';
import '../models/game_profile.dart';

// FIX: Swapped SwipeDetector with Flame's native PanDetector mixin
class AIRunnerGame extends FlameGame with HasCollisionDetection, PanDetector {
  final GameProfile profile;
  final ValueChanged<int> onCoinsUpdated;
  final ValueChanged<int> onDistanceUpdated;
  final VoidCallback onGameOver;

  AIRunnerGame({
    required this.profile,
    required this.onCoinsUpdated,
    required this.onDistanceUpdated,
    required this.onGameOver,
  });

  late PlayerComponent player;
  late BackgroundComponent background;
  
  double gameSpeed = 350.0;
  double distanceTraveled = 0.0;
  int collectedCoins = 0;
  bool isRunning = true;
  ui.Image? characterImage;

  double _spawnTimer = 0.0;
  final double _spawnInterval = 1.8;
  final Random _rng = Random();

  // Internal state fields to calculate local swipes via panning
  Vector2? _panStartPosition;
  final double _swipeThreshold = 30.0; // Minimum drag pixels to register a swipe

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    
    if (profile.localAvatarPath != null && File(profile.localAvatarPath!).existsSync()) {
      try {
        final bytes = await File(profile.localAvatarPath!).readAsBytes();
        final codec = await ui.instantiateImageCodec(bytes);
        final frame = await codec.getNextFrame();
        characterImage = frame.image;
      } catch (_) {
        characterImage = null; 
      }
    }

    background = BackgroundComponent();
    await add(background);

    player = PlayerComponent(characterImage: characterImage);
    await add(player);
  }

  @override
  void update(double dt) {
    if (!isRunning) return;

    super.update(dt);
    
    gameSpeed += 4.5 * dt; 
    distanceTraveled += (gameSpeed * dt) / 10;
    onDistanceUpdated(distanceTraveled.toInt());

    _spawnTimer += dt;
    if (_spawnTimer >= _spawnInterval) {
      _spawnTimer = 0.0;
      _spawnEntityCluster();
    }
  }

  void _spawnEntityCluster() {
    int targetLane = _rng.nextInt(3) - 1; 
    if (_rng.nextBool()) {
      add(ObstacleComponent(lane: targetLane, initialSpeed: gameSpeed));
    } else {
      add(CollectibleComponent(lane: targetLane, initialSpeed: gameSpeed));
    }
  }

  // --- NATIVE SWIPE DETECTOR IMPLEMENTATION VIA PANNING ---

  @override
  void onPanStart(DragStartInfo info) {
    _panStartPosition = info.eventPosition.widget;
  }

  @override
  void onPanUpdate(DragUpdateInfo info) {
    if (_panStartPosition == null) return;

    final currentPosition = info.eventPosition.widget;
    final Vector2 delta = currentPosition - _panStartPosition!;

    // Check if total drag length crosses our minimal swipe threshold
    if (delta.length > _swipeThreshold) {
      if (delta.x.abs() > delta.y.abs()) {
        // Horizontal dominance
        if (delta.x > 0) {
          onSwipeRight();
        } else {
          onSwipeLeft();
        }
      } else {
        // Vertical dominance
        if (delta.y > 0) {
          onSwipeDown();
        } else {
          onSwipeUp();
        }
      }
      // Reset position so a single long drag doesn't trigger multiple rapid inputs
      _panStartPosition = null; 
    }
  }

  @override
  void onPanEnd(DragEndInfo info) {
    _panStartPosition = null;
  }

  // --- CONTEXT DIRECTIONAL MOVEMENT METHODS ---

  void onSwipeLeft() {
    if (isRunning) player.moveLane(-1);
  }

  void onSwipeRight() {
    if (isRunning) player.moveLane(1);
  }

  void onSwipeUp() {
    if (isRunning) player.triggerJump();
  }

  void onSwipeDown() {
    if (isRunning) player.triggerSlide();
  }

  void handleCollisionWithObstacle() {
    isRunning = false;
    onGameOver();
  }

  void handleCoinCollection() {
    collectedCoins += 1;
    onCoinsUpdated(collectedCoins);
  }
}