import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'models.dart';

class PlannerStore {
  static const _subjectsKey = 'study_planner_subjects';
  static const _tasksKey = 'study_planner_tasks';

  Future<({List<Subject> subjects, List<StudyTask> tasks})> load() async {
    final prefs = await SharedPreferences.getInstance();
    final subjectsRaw = prefs.getString(_subjectsKey);
    final tasksRaw = prefs.getString(_tasksKey);
    final subjects = subjectsRaw == null
        ? <Subject>[]
        : (jsonDecode(subjectsRaw) as List)
              .map((s) => Subject.fromJson(s as Map<String, dynamic>))
              .toList();
    final tasks = tasksRaw == null
        ? <StudyTask>[]
        : StudyTask.decodeList(tasksRaw);
    return (subjects: subjects, tasks: tasks);
  }

  Future<void> save(List<Subject> subjects, List<StudyTask> tasks) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _subjectsKey,
      jsonEncode(subjects.map((s) => s.toJson()).toList()),
    );
    await prefs.setString(_tasksKey, StudyTask.encodeList(tasks));
  }
}
