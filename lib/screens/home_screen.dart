import 'dart:io';
import 'package:flutter/material.dart';
import '../services/storage_service.dart';
import '../models/game_profile.dart';
import 'avatar_screen.dart';
import 'game_play_screen.dart';

class HomeScreen extends StatefulWidget {
  final StorageService storageService;
  const HomeScreen({super.key, required this.storageService});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late GameProfile _profile;

  @override
  void initState() {
    super.initState();
    _profile = widget.storageService.loadProfile();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF0F2027), Color(0xFF203A43), Color(0xFF2C5364)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildHeader(),
                const Spacer(),
                _buildAvatarPreview(),
                const Spacer(),
                _buildActionButtons(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.07),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white.withOpacity(0.1)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text("HIGH SCORE", style: TextStyle(color: Colors.white70, fontSize: 12)),
              Text("${_profile.highScore} m", style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
            ],
          ),
          Row(
            children: [
              const Icon(Icons.monetization_on, color: Colors.amber),
              const SizedBox(width: 6),
              Text("${_profile.totalCoins}", style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
            ],
          )
        ],
      ),
    );
  }

  Widget _buildAvatarPreview() {
    return Center(
      child: Container(
        width: 180,
        height: 180,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: Colors.cyan, width: 4),
          boxShadow: [BoxShadow(color: Colors.cyan.withOpacity(0.4), blurRadius: 20)],
        ),
        child: ClipOval(
          child: _profile.localAvatarPath != null && File(_profile.localAvatarPath!).existsSync()
              ? Image.file(File(_profile.localAvatarPath!), fit: BoxFit.cover)
              : const BackgroundPlaceholder(),
        ),
      ),
    );
  }

  Widget _buildActionButtons() {
    return Column(
      children: [
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            padding: const EdgeInsets.symmetric(vertical: 18),
            backgroundColor: Colors.cyanAccent.shade700,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          ),
          onPressed: () {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => GamePlayScreen(
                  profile: _profile,
                  storageService: widget.storageService,
                ),
              ),
            ).then((_) => setState(() => _profile = widget.storageService.loadProfile()));
          },
          child: const Center(child: Text("LAUNCH GAME", style: TextStyle(color: Colors.black, fontSize: 18, fontWeight: FontWeight.bold))),
        ),
        const SizedBox(height: 12),
        OutlinedButton(
          style: OutlinedButton.styleFrom(
            padding: const EdgeInsets.symmetric(vertical: 16),
            side: const BorderSide(color: Colors.white30),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          ),
          onPressed: () {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => AvatarScreen(
                  storageService: widget.storageService,
                  onAvatarGenerated: () => setState(() => _profile = widget.storageService.loadProfile()),
                ),
              ),
            );
          },
          child: const Center(child: Text("GENERATE AI CHARACTER", style: TextStyle(color: Colors.white, fontSize: 16))),
        ),
      ],
    );
  }
}

class BackgroundPlaceholder extends StatelessWidget {
  const BackgroundPlaceholder({super.key});
  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.black38,
      child: const Icon(Icons.psychology, size: 72, color: Colors.white30),
    );
  }
}