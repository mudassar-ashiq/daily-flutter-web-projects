import 'models.dart';

// A week of sample drinks so the screens are not empty on first run.
// Amounts are realistic — a glass here and there, a bottle after lunch.
List<WaterEntry> sampleEntries() {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final entries = <WaterEntry>[];
  var n = 0;

  void add(int daysAgo, int hour, int minute, int ml) {
    final day = today.subtract(Duration(days: daysAgo));
    entries.add(
      WaterEntry(
        id: 'sample-${n++}',
        time: DateTime(day.year, day.month, day.day, hour, minute),
        ml: ml,
      ),
    );
  }

  add(6, 8, 5, 250);
  add(6, 10, 40, 500);
  add(6, 13, 15, 250);
  add(6, 16, 30, 500);
  add(6, 20, 10, 250);
  add(5, 8, 20, 250);
  add(5, 11, 0, 250);
  add(5, 14, 45, 500);
  add(5, 19, 30, 250);
  add(4, 9, 0, 500);
  add(4, 12, 30, 250);
  add(4, 15, 0, 250);
  add(4, 18, 20, 500);
  add(4, 21, 0, 250);
  add(3, 8, 10, 250);
  add(3, 13, 0, 500);
  add(3, 17, 45, 250);
  add(2, 8, 30, 250);
  add(2, 10, 15, 250);
  add(2, 13, 30, 500);
  add(2, 16, 0, 500);
  add(2, 19, 50, 250);
  add(1, 8, 0, 250);
  add(1, 11, 20, 500);
  add(1, 14, 0, 250);
  add(1, 17, 30, 500);
  add(1, 20, 15, 250);
  add(0, 8, 15, 250);
  add(0, 10, 30, 500);
  add(0, 13, 0, 250);

  return entries;
}
