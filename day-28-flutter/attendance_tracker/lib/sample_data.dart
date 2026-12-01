import 'models.dart';

// A starting set of subjects for a fifth-semester BSSE student.
List<Subject> sampleSubjects() {
  final now = DateTime.now().millisecondsSinceEpoch;
  return [
    Subject(
      id: 's1-$now',
      name: 'Mobile Application Development',
      colorValue: 0xFF2E7D6F,
      classesHeld: 24,
      classesAttended: 21,
    ),
    Subject(
      id: 's2-$now',
      name: 'Software Construction & Development',
      colorValue: 0xFF3E5C9A,
      classesHeld: 22,
      classesAttended: 17,
    ),
    Subject(
      id: 's3-$now',
      name: 'Operating Systems',
      colorValue: 0xFF7A4FA3,
      classesHeld: 20,
      classesAttended: 18,
    ),
    Subject(
      id: 's4-$now',
      name: 'Parallel & Distributed Computing',
      colorValue: 0xFFB05A2A,
      classesHeld: 18,
      classesAttended: 15,
    ),
    Subject(
      id: 's5-$now',
      name: 'Game Programming',
      colorValue: 0xFF8A6D1B,
      classesHeld: 20,
      classesAttended: 19,
    ),
    Subject(
      id: 's6-$now',
      name: 'Technical & Business Writing',
      colorValue: 0xFF4A7A3A,
      classesHeld: 16,
      classesAttended: 12,
    ),
  ];
}
