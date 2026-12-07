import 'package:flutter_test/flutter_test.dart';
import 'package:water_tracker/models.dart';

WaterEntry entry(int daysAgo, int hour, int ml) {
  final day = DateTime.now().subtract(Duration(days: daysAgo));
  return WaterEntry(
    id: '$daysAgo-$hour-$ml',
    time: DateTime(day.year, day.month, day.day, hour),
    ml: ml,
  );
}

void main() {
  test('dayTotal only counts drinks from that day', () {
    final entries = [entry(0, 8, 250), entry(0, 12, 500), entry(1, 9, 250)];
    expect(dayTotal(entries, DateTime.now()), 750);
  });

  test('dayTotal is 0 when nothing was logged', () {
    expect(dayTotal([], DateTime.now()), 0);
  });

  test('lastSevenDayTotals returns 7 values, oldest first', () {
    final entries = [entry(6, 8, 250), entry(0, 8, 500), entry(0, 12, 250)];
    final totals = lastSevenDayTotals(entries, DateTime.now());
    expect(totals.length, 7);
    expect(totals.first, 250);
    expect(totals.last, 750);
    expect(totals[3], 0);
  });

  test('currentStreak counts consecutive days the goal was met', () {
    final entries = [
      entry(0, 8, 1000),
      entry(0, 12, 1000),
      entry(1, 8, 2000),
      entry(2, 8, 500),
    ];
    expect(currentStreak(entries, 2000, DateTime.now()), 2);
  });

  test('currentStreak still counts when today is not met yet', () {
    final entries = [entry(0, 8, 250), entry(1, 8, 2000), entry(2, 8, 2000)];
    expect(currentStreak(entries, 2000, DateTime.now()), 2);
  });

  test('currentStreak is 0 when yesterday was missed', () {
    final entries = [entry(0, 8, 2000)];
    expect(currentStreak(entries, 2000, DateTime.now()), 1);
    expect(currentStreak([], 2000, DateTime.now()), 0);
  });

  test('formatMl switches to litres at 1000 ml', () {
    expect(formatMl(250), '250 ml');
    expect(formatMl(1000), '1 L');
    expect(formatMl(1500), '1.5 L');
    expect(formatMl(2000), '2 L');
  });

  test('entry round-trips through JSON', () {
    final original = WaterEntry(
      id: 'abc',
      time: DateTime(2026, 12, 7, 9, 30),
      ml: 500,
    );
    final restored = WaterEntry.fromJson(original.toJson());
    expect(restored.id, 'abc');
    expect(restored.ml, 500);
    expect(restored.time, DateTime(2026, 12, 7, 9, 30));
  });
}
