import 'package:flutter/material.dart';

class Subject {
  Subject({
    required this.id,
    required this.name,
    required this.colorValue,
    this.requiredPercent = 75,
    this.classesHeld = 0,
    this.classesAttended = 0,
  });

  final String id;
  final String name;
  final int colorValue;

  // Most universities ask for at least 75% attendance.
  final int requiredPercent;
  int classesHeld;
  int classesAttended;

  Color get color => Color(colorValue);

  double get percentage {
    if (classesHeld == 0) return 0;
    return classesAttended / classesHeld * 100;
  }

  bool get isBelowRequired => classesHeld > 0 && percentage < requiredPercent;

  // How many more classes in a row must be attended to reach the target.
  int classesNeededToReachTarget() {
    if (percentage >= requiredPercent) return 0;
    var attended = classesAttended;
    var held = classesHeld;
    var needed = 0;
    while (attended * 100 < requiredPercent * held) {
      attended++;
      held++;
      needed++;
    }
    return needed;
  }

  // How many classes can still be missed while staying at or above target.
  int classesCanStillMiss() {
    if (classesHeld == 0) return 0;
    var canMiss = 0;
    while ((classesAttended * 100) >=
        requiredPercent * (classesHeld + canMiss + 1)) {
      canMiss++;
    }
    return canMiss;
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'colorValue': colorValue,
    'requiredPercent': requiredPercent,
    'classesHeld': classesHeld,
    'classesAttended': classesAttended,
  };

  factory Subject.fromJson(Map<String, dynamic> json) => Subject(
    id: json['id'] as String,
    name: json['name'] as String,
    colorValue: json['colorValue'] as int,
    requiredPercent: (json['requiredPercent'] as num?)?.toInt() ?? 75,
    classesHeld: (json['classesHeld'] as num?)?.toInt() ?? 0,
    classesAttended: (json['classesAttended'] as num?)?.toInt() ?? 0,
  );
}

double overallPercentage(List<Subject> subjects) {
  final held = subjects.fold<int>(0, (sum, s) => sum + s.classesHeld);
  final attended = subjects.fold<int>(0, (sum, s) => sum + s.classesAttended);
  if (held == 0) return 0;
  return attended / held * 100;
}
