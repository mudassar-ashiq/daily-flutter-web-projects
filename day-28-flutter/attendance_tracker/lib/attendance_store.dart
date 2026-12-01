import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'models.dart';

class AttendanceStore {
  static const _key = 'attendance_tracker_subjects';

  Future<List<Subject>> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null) return [];
    final decoded = jsonDecode(raw) as List;
    return decoded
        .map((item) => Subject.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<void> save(List<Subject> subjects) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = jsonEncode(subjects.map((s) => s.toJson()).toList());
    await prefs.setString(_key, raw);
  }
}
