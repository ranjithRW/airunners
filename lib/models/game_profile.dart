import 'dart:convert';

class GameProfile {
  final int highScore;
  final int totalCoins;
  final List<String> unlockedBiomes;
  final String? localAvatarPath;
  final bool isMusicOn;
  final bool isVibrationOn;

  GameProfile({
    this.highScore = 0,
    this.totalCoins = 0,
    this.unlockedBiomes = const ['City'],
    this.localAvatarPath,
    this.isMusicOn = true,
    this.isVibrationOn = true,
  });

  GameProfile copyWith({
    int? highScore,
    int? totalCoins,
    List<String>? unlockedBiomes,
    String? localAvatarPath,
    bool? isMusicOn,
    bool? isVibrationOn,
  }) {
    return GameProfile(
      highScore: highScore ?? this.highScore,
      totalCoins: totalCoins ?? this.totalCoins,
      unlockedBiomes: unlockedBiomes ?? this.unlockedBiomes,
      localAvatarPath: localAvatarPath ?? this.localAvatarPath,
      isMusicOn: isMusicOn ?? this.isMusicOn,
      isVibrationOn: isVibrationOn ?? this.isVibrationOn,
    );
  }

  Map<String, dynamic> toMap() => {
        'highScore': highScore,
        'totalCoins': totalCoins,
        'unlockedBiomes': unlockedBiomes,
        'localAvatarPath': localAvatarPath,
        'isMusicOn': isMusicOn,
        'isVibrationOn': isVibrationOn,
      };

  factory GameProfile.fromMap(Map<String, dynamic> map) => GameProfile(
        highScore: map['highScore'] ?? 0,
        totalCoins: map['totalCoins'] ?? 0,
        unlockedBiomes: List<String>.from(map['unlockedBiomes'] ?? ['City']),
        localAvatarPath: map['localAvatarPath'],
        isMusicOn: map['isMusicOn'] ?? true,
        isVibrationOn: map['isVibrationOn'] ?? true,
      );

  String toJson() => json.encode(toMap());
  factory GameProfile.fromJson(String source) => GameProfile.fromMap(json.decode(source));
}