import 'package:flutter/material.dart';

import 'models.dart';

// A few starter subjects and tasks so the first run is not an empty screen.
List<Subject> sampleSubjects() => [
  Subject(
    id: 'mad',
    name: 'Mobile App Dev',
    colorValue: Colors.indigo.toARGB32(),
  ),
  Subject(
    id: 'scad',
    name: 'Software Construction',
    colorValue: Colors.teal.toARGB32(),
  ),
  Subject(
    id: 'os',
    name: 'Operating Systems',
    colorValue: Colors.deepOrange.toARGB32(),
  ),
  Subject(
    id: 'tabw',
    name: 'Tech & Business Writing',
    colorValue: Colors.brown.toARGB32(),
  ),
];

List<StudyTask> sampleTasks(DateTime now) => [
  StudyTask(
    id: 't1',
    title: 'Revise quiz prep notes',
    subjectId: 'scad',
    dueDate: now.add(const Duration(days: 1)),
  ),
  StudyTask(
    id: 't2',
    title: 'Finish lab assignment',
    subjectId: 'mad',
    dueDate: now.add(const Duration(days: 3)),
  ),
  StudyTask(
    id: 't3',
    title: 'Read memory management chapter',
    subjectId: 'os',
    dueDate: now.add(const Duration(days: 5)),
  ),
  StudyTask(
    id: 't4',
    title: 'Draft internship email',
    subjectId: 'tabw',
    dueDate: now,
    done: true,
  ),
];
