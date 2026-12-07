import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'models.dart';

// Entries and the daily goal are saved as JSON on the device.
class WaterStore {
  static const _entriesKey = 'water_entries';
  static const _goalKey = 'water_goal_ml';

  Future<List<WaterEntry>> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_entriesKey);
    if (raw == null) return [];
    final decoded = jsonDecode(raw) as List<dynamic>;
    return decoded
        .map((e) => WaterEntry.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<void> save(List<WaterEntry> entries) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = jsonEncode(entries.map((e) => e.toJson()).toList());
    await prefs.setString(_entriesKey, raw);
  }

  Future<int> loadGoal() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_goalKey) ?? 2000;
  }

  Future<void> saveGoal(int goalMl) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_goalKey, goalMl);
  }
}
