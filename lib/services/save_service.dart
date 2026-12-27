import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/player.dart';

class SaveService {
  static const String _key = 'cashflow_save_v1';

  static Future<void> saveGame({
    required Player player,
    required bool isInRatRace,
    required int turn,
    required String lastEvent,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final data = {
      'player': player.toJson(),
      'isInRatRace': isInRatRace,
      'turn': turn,
      'lastEvent': lastEvent,
      'savedAt': DateTime.now().toIso8601String(),
    };
    await prefs.setString(_key, jsonEncode(data));
  }

  static Future<Map<String, dynamic>?> loadGame() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null) return null;
    try {
      return jsonDecode(raw) as Map<String, dynamic>;
    } catch (_) {
      return null;
    }
  }

  static Future<void> clearSave() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
  }

  static Future<bool> hasSave() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.containsKey(_key);
  }
}
