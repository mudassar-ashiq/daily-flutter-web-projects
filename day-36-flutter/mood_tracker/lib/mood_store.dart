import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'models.dart';

// Entries are saved as JSON on the device.
class MoodStore {
  static const _entriesKey = 'mood_entries';

  Future<List<MoodEntry>> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_entriesKey);
    if (raw == null) return [];
    final decoded = jsonDecode(raw) as List<dynamic>;
    return decoded
        .map((e) => MoodEntry.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<void> save(List<MoodEntry> entries) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = jsonEncode(entries.map((e) => e.toJson()).toList());
    await prefs.setString(_entriesKey, raw);
  }
}
