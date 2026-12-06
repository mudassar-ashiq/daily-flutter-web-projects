import 'package:flutter_test/flutter_test.dart';
import 'package:sleep_tracker/models.dart';

void main() {
  group('SleepEntry duration', () {
    test('overnight sleep counts past midnight', () {
      final entry = SleepEntry(
        id: '1',
        date: DateTime(2026, 12, 4),
        bedMinutes: 23 * 60 + 30,
        wakeMinutes: 7 * 60 + 10,
        quality: 4,
      );
      expect(entry.durationMinutes, 7 * 60 + 40);
      expect(entry.durationLabel, '7h 40m');
    });

    test('same-evening nap stays on one day', () {
      final entry = SleepEntry(
        id: '2',
        date: DateTime(2026, 12, 4),
        bedMinutes: 22 * 60,
        wakeMinutes: 23 * 60 + 30,
        quality: 3,
      );
      expect(entry.durationMinutes, 90);
    });

    test('exactly midnight wake time works', () {
      final entry = SleepEntry(
        id: '3',
        date: DateTime(2026, 12, 4),
        bedMinutes: 22 * 60,
        wakeMinutes: 0,
        quality: 3,
      );
      expect(entry.durationMinutes, 120);
    });
  });

  test('toJson and fromJson round trip', () {
    final entry = SleepEntry(
      id: 'abc',
      date: DateTime(2026, 12, 3),
      bedMinutes: 1410,
      wakeMinutes: 430,
      quality: 5,
      note: 'Good night',
    );
    final restored = SleepEntry.fromJson(entry.toJson());
    expect(restored.id, 'abc');
    expect(restored.date, DateTime(2026, 12, 3));
    expect(restored.durationMinutes, entry.durationMinutes);
    expect(restored.quality, 5);
    expect(restored.note, 'Good night');
  });

  test('average duration ignores nothing and handles empty list', () {
    expect(averageDurationMinutes([]), 0);
    final entries = [
      SleepEntry(
        id: '1',
        date: DateTime(2026, 12, 4),
        bedMinutes: 1380,
        wakeMinutes: 420,
        quality: 4,
      ),
      SleepEntry(
        id: '2',
        date: DateTime(2026, 12, 3),
        bedMinutes: 1410,
        wakeMinutes: 390,
        quality: 3,
      ),
    ];
    // 8h and 7h average to 7h30m = 450 minutes.
    expect(averageDurationMinutes(entries), 450);
  });

  test('last seven nights drops older entries and sorts oldest first', () {
    final today = DateTime(2026, 12, 5);
    final entries = [
      SleepEntry(
        id: 'old',
        date: DateTime(2026, 11, 20),
        bedMinutes: 1380,
        wakeMinutes: 420,
        quality: 4,
      ),
      SleepEntry(
        id: 'new',
        date: DateTime(2026, 12, 5),
        bedMinutes: 1380,
        wakeMinutes: 420,
        quality: 4,
      ),
      SleepEntry(
        id: 'mid',
        date: DateTime(2026, 12, 2),
        bedMinutes: 1380,
        wakeMinutes: 420,
        quality: 4,
      ),
    ];
    final recent = lastSevenNights(entries, today);
    expect(recent.length, 2);
    expect(recent.first.id, 'mid');
    expect(recent.last.id, 'new');
  });

  test('time formatting uses 12-hour clock', () {
    expect(formatTimeOfDay(0), '12:00 AM');
    expect(formatTimeOfDay(23 * 60 + 30), '11:30 PM');
    expect(formatTimeOfDay(7 * 60 + 5), '7:05 AM');
    expect(formatTimeOfDay(12 * 60), '12:00 PM');
  });
}
