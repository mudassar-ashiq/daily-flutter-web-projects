import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'models.dart';

// Loads and saves the sleep entries as one JSON list.
class SleepStore {
  static const _key = 'sleep_entries_v1';

  Future<List<SleepEntry>> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null || raw.isEmpty) return [];
    final decoded = jsonDecode(raw) as List<dynamic>;
    return decoded
        .map((item) => SleepEntry.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<void> save(List<SleepEntry> entries) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = jsonEncode(entries.map((e) => e.toJson()).toList());
    await prefs.setString(_key, raw);
  }
}
