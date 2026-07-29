import 'package:shared_preferences/shared_preferences.dart';
import '../models/roadmap.dart';

class StorageService {
  static const String _keyRoadmaps = 'skillpath_roadmaps';
  static const String _keyActiveId = 'skillpath_active_id';
  static const String _keyStreak = 'skillpath_streak_count';
  static const String _keyLastActiveDate = 'skillpath_last_active';
  static const String _keyTimeInvested = 'skillpath_time_invested';
  static const String _keyUserName = 'skillpath_username';

  static SharedPreferences? _prefs;

  static Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  static SharedPreferences get prefs {
    if (_prefs == null) {
      throw Exception("StorageService not initialized. Call init() first.");
    }
    return _prefs!;
  }

  // --- ROADMAP PERSISTENCE ---

  static Future<void> saveRoadmaps(List<Roadmap> roadmaps) async {
    final List<String> jsonList = roadmaps.map((r) => r.toJson()).toList();
    await prefs.setStringList(_keyRoadmaps, jsonList);
  }

  static List<Roadmap> loadRoadmaps() {
    final List<String>? jsonList = prefs.getStringList(_keyRoadmaps);
    if (jsonList == null) return [];
    try {
      return jsonList.map((jsonStr) => Roadmap.fromJson(jsonStr)).toList();
    } catch (e) {
      print('Error parsing persisted roadmaps: $e');
      return [];
    }
  }

  static Future<void> saveActiveRoadmapId(String id) async {
    await prefs.setString(_keyActiveId, id);
  }

  static String? loadActiveRoadmapId() {
    return prefs.getString(_keyActiveId);
  }

  // --- STREAK & METRICS PERSISTENCE ---

  static Future<void> saveStreak(int count) async {
    await prefs.setInt(_keyStreak, count);
  }

  static int loadStreak() {
    return prefs.getInt(_keyStreak) ?? 0;
  }

  static Future<void> saveLastActiveDate(String dateStr) async {
    await prefs.setString(_keyLastActiveDate, dateStr);
  }

  static String? loadLastActiveDate() {
    return prefs.getString(_keyLastActiveDate);
  }

  static Future<void> saveTimeInvested(double hours) async {
    await prefs.setDouble(_keyTimeInvested, hours);
  }

  static double loadTimeInvested() {
    return prefs.getDouble(_keyTimeInvested) ?? 0.0;
  }

  static Future<void> saveUserName(String name) async {
    await prefs.setString(_keyUserName, name);
  }

  static String loadUserName() {
    return prefs.getString(_keyUserName) ?? 'Lucky';
  }

  // --- CLEAN UP ---

  static Future<void> clearAll() async {
    await prefs.remove(_keyRoadmaps);
    await prefs.remove(_keyActiveId);
    await prefs.remove(_keyStreak);
    await prefs.remove(_keyLastActiveDate);
    await prefs.remove(_keyTimeInvested);
  }
}
