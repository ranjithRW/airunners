import 'package:shared_preferences/shared_preferences.dart';
import '../models/game_profile.dart';

class StorageService {
  static const String _profileKey = 'ai_runner_profile_v1';
  late final SharedPreferences _prefs;

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  GameProfile loadProfile() {
    final raw = _prefs.getString(_profileKey);
    if (raw == null) return GameProfile();
    try {
      return GameProfile.fromJson(raw);
    } catch (_) {
      return GameProfile();
    }
  }

  Future<void> saveProfile(GameProfile profile) async {
    await _prefs.setString(_profileKey, profile.toJson());
  }
}