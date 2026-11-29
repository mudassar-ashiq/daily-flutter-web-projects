import 'dart:convert';

import 'package:flutter/material.dart';

class Subject {
  Subject({required this.id, required this.name, required this.colorValue});

  final String id;
  final String name;
  final int colorValue;

  Color get color => Color(colorValue);

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'colorValue': colorValue,
  };

  factory Subject.fromJson(Map<String, dynamic> json) => Subject(
    id: json['id'] as String,
    name: json['name'] as String,
    colorValue: json['colorValue'] as int,
  );
}

class StudyTask {
  StudyTask({
    required this.id,
    required this.title,
    required this.subjectId,
    required this.dueDate,
    this.done = false,
  });

  final String id;
  final String title;
  final String subjectId;
  final DateTime dueDate;
  bool done;

  bool isOverdue(DateTime now) {
    final today = DateTime(now.year, now.month, now.day);
    final due = DateTime(dueDate.year, dueDate.month, dueDate.day);
    return !done && due.isBefore(today);
  }

  bool isDueThisWeek(DateTime now) {
    final today = DateTime(now.year, now.month, now.day);
    final due = DateTime(dueDate.year, dueDate.month, dueDate.day);
    final endOfWeek = today.add(const Duration(days: 7));
    return !done && !due.isBefore(today) && !due.isAfter(endOfWeek);
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'subjectId': subjectId,
    'dueDate': dueDate.toIso8601String(),
    'done': done,
  };

  factory StudyTask.fromJson(Map<String, dynamic> json) => StudyTask(
    id: json['id'] as String,
    title: json['title'] as String,
    subjectId: json['subjectId'] as String,
    dueDate: DateTime.parse(json['dueDate'] as String),
    done: json['done'] as bool? ?? false,
  );

  static String encodeList(List<StudyTask> tasks) =>
      jsonEncode(tasks.map((t) => t.toJson()).toList());

  static List<StudyTask> decodeList(String raw) {
    final decoded = jsonDecode(raw) as List;
    return decoded
        .map((t) => StudyTask.fromJson(t as Map<String, dynamic>))
        .toList();
  }
}

// Fraction of a subject's tasks that are done, 0 when there are none.
double subjectProgress(String subjectId, List<StudyTask> tasks) {
  final mine = tasks.where((t) => t.subjectId == subjectId).toList();
  if (mine.isEmpty) return 0;
  final done = mine.where((t) => t.done).length;
  return done / mine.length;
}

String dueLabel(DateTime dueDate, {DateTime? now}) {
  final today = now ?? DateTime.now();
  final startOfToday = DateTime(today.year, today.month, today.day);
  final due = DateTime(dueDate.year, dueDate.month, dueDate.day);
  final days = due.difference(startOfToday).inDays;
  if (days < 0) return 'Overdue by ${-days} ${-days == 1 ? 'day' : 'days'}';
  if (days == 0) return 'Due today';
  if (days == 1) return 'Due tomorrow';
  return 'Due in $days days';
}

String formatDate(DateTime date) {
  const months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];
  return '${date.day} ${months[date.month - 1]} ${date.year}';
}

String newId() => DateTime.now().microsecondsSinceEpoch.toString();
