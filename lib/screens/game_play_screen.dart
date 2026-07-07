import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import '../game/ai_runner_game.dart';
import '../models/game_profile.dart';
import '../services/storage_service.dart';

class GamePlayScreen extends StatefulWidget {
  final GameProfile profile;
  final StorageService storageService;

  const GamePlayScreen({super.key, required this.profile, required this.storageService});

  @override
  State<GamePlayScreen> createState() => _GamePlayScreenState();
}

class _GamePlayScreenState extends State<GamePlayScreen> {
  late AIRunnerGame _game;
  int _coins = 0;
  int _distance = 0;
  bool _isGameOver = false;

  @override
  void initState() {
    super.initState();
    _game = AIRunnerGame(
      profile: widget.profile,
      onCoinsUpdated: (val) => setState(() => _coins = val),
      onDistanceUpdated: (val) => setState(() => _distance = val),
      onGameOver: _handleGameOver,
    );
  }

  void _handleGameOver() async {
    setState(() => _isGameOver = true);
    final currentProfile = widget.storageService.loadProfile();
    
    int newHighScore = _distance > currentProfile.highScore ? _distance : currentProfile.highScore;
    int updatedCoins = currentProfile.totalCoins + _coins;

    await widget.storageService.saveProfile(
      currentProfile.copyWith(highScore: newHighScore, totalCoins: updatedCoins),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          GameWidget(game: _game),
          Positioned(
            top: 48,
            left: 24,
            right: 24,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildStatChip("METERS", "$_distance m", Colors.cyan),
                _buildStatChip("COINS", "$_coins", Colors.amber),
              ],
            ),
          ),
          if (_isGameOver) _buildGameOverOverlay(),
        ],
      ),
    );
  }

  Widget _buildStatChip(String label, String value, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.black54,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.5)),
      ),
      child: Text("$label: $value", style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
    );
  }

  Widget _buildGameOverOverlay() {
    return Container(
      color: Colors.black87,
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text("GAME OVER", style: TextStyle(color: Colors.redAccent, fontSize: 40, fontWeight: FontWeight.w900, letterSpacing: 2)),
            const SizedBox(height: 24),
            Text("Distance: $_distance m", style: const TextStyle(color: Colors.white, fontSize: 20)),
            Text("Coins Found: $_coins", style: const TextStyle(color: Colors.amber, fontSize: 20)),
            const SizedBox(height: 40),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.cyan, padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16)),
              onPressed: () => Navigator.of(context).pop(),
              child: const Text("Return to Menu", style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
            )
          ],
        ),
      ),
    );
  }
}