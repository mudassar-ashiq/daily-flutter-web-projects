import 'models.dart';

// A week of nights so the app does not start empty. The dates are relative
// to today, so the chart always shows the last seven days.
List<SleepEntry> sampleEntries() {
  final today = DateTime.now();
  final night = DateTime(today.year, today.month, today.day);

  // bedtime, wake time, quality, note
  const week = [
    (23 * 60 + 40, 7 * 60 + 5, 4, 'Slept well, no alarm needed'),
    (0 * 60 + 15, 7 * 60 + 30, 3, 'Stayed up finishing an assignment'),
    (23 * 60 + 10, 6 * 60 + 45, 4, ''),
    (23 * 60 + 55, 8 * 60 + 10, 5, 'Best sleep this week'),
    (1 * 60 + 20, 7 * 60 + 0, 2, 'Kept waking up, room was hot'),
    (23 * 60 + 30, 7 * 60 + 20, 4, ''),
    (22 * 60 + 50, 6 * 60 + 30, 4, 'Early night before a morning class'),
  ];

  final entries = <SleepEntry>[];
  for (var i = 0; i < week.length; i++) {
    final data = week[i];
    entries.add(
      SleepEntry(
        id: 'sample-$i',
        date: night.subtract(Duration(days: 6 - i)),
        bedMinutes: data.$1,
        wakeMinutes: data.$2,
        quality: data.$3,
        note: data.$4,
      ),
    );
  }
  return entries;
}
