import 'models.dart';

// Six sample days so the screens are not empty on first run.
// They are dated back from yesterday, so today is left free to log.
List<MoodEntry> sampleEntries(DateTime today) {
  final day = DateTime(today.year, today.month, today.day);
  return [
    MoodEntry(
      id: 'sample-1',
      date: day.subtract(const Duration(days: 1)),
      level: 4,
      note: 'Finished the SCaD lab early, felt good about it.',
      tags: ['Study'],
    ),
    MoodEntry(
      id: 'sample-2',
      date: day.subtract(const Duration(days: 2)),
      level: 3,
      note: 'Normal day, classes and a bit of revision.',
      tags: ['Study'],
    ),
    MoodEntry(
      id: 'sample-3',
      date: day.subtract(const Duration(days: 3)),
      level: 5,
      note: 'Cricket with friends in the evening.',
      tags: ['Friends', 'Exercise'],
    ),
    MoodEntry(
      id: 'sample-4',
      date: day.subtract(const Duration(days: 4)),
      level: 2,
      note: 'Slept badly and the morning lecture dragged.',
      tags: ['Sleep'],
    ),
    MoodEntry(
      id: 'sample-5',
      date: day.subtract(const Duration(days: 5)),
      level: 4,
      note: 'Family dinner, good food and no assignments due.',
      tags: ['Family'],
    ),
    MoodEntry(
      id: 'sample-6',
      date: day.subtract(const Duration(days: 6)),
      level: 3,
      note: 'Rainy day, stayed in and watched a match.',
      tags: ['Weather'],
    ),
  ];
}
