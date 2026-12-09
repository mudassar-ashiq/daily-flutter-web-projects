import 'package:flutter_test/flutter_test.dart';
import 'package:mood_tracker/models.dart';

void main() {
  final today = DateTime(2026, 12, 9);

  List<MoodEntry> entriesFor(List<int> levels) {
    return [
      for (var i = 0; i < levels.length; i++)
        MoodEntry(
          id: 'e$i',
          date: today.subtract(Duration(days: i)),
          level: levels[i],
        ),
    ];
  }

  group('moodLabel', () {
    test('maps 1 to 5 to the right words', () {
      expect(moodLabel(1), 'Bad');
      expect(moodLabel(3), 'Okay');
      expect(moodLabel(5), 'Great');
    });

    test('out of range falls back to Okay', () {
      expect(moodLabel(0), 'Okay');
      expect(moodLabel(6), 'Okay');
    });
  });

  group('entryForDay', () {
    test('finds the entry for a day and null when there is none', () {
      final entries = entriesFor([4, 3]);
      expect(entryForDay(entries, today)?.level, 4);
      expect(
        entryForDay(entries, today.subtract(const Duration(days: 5))),
        isNull,
      );
    });
  });

  group('weekAverage', () {
    test('averages the last 7 days', () {
      final entries = entriesFor([5, 4, 3, 2, 1]);
      expect(weekAverage(entries, today), 3.0);
    });

    test('is 0 when nothing was logged', () {
      expect(weekAverage([], today), 0);
    });

    test('ignores entries older than a week', () {
      final entries = entriesFor([5])
        ..add(
          MoodEntry(
            id: 'old',
            date: today.subtract(const Duration(days: 10)),
            level: 1,
          ),
        );
      expect(weekAverage(entries, today), 5.0);
    });
  });

  group('lastSevenDayScores', () {
    test('returns 7 scores oldest first, 0 for missing days', () {
      final entries = entriesFor([5, 4]);
      final scores = lastSevenDayScores(entries, today);
      expect(scores.length, 7);
      expect(scores[5], 4);
      expect(scores[6], 5);
      expect(scores[0], 0);
    });
  });

  group('currentStreak', () {
    test('counts consecutive logged days', () {
      expect(currentStreak(entriesFor([4, 3, 5]), today), 3);
    });

    test('starts from yesterday when today is not logged yet', () {
      final entries = entriesFor([4, 3])
          .map(
            (e) => e.copyWith(date: e.date.subtract(const Duration(days: 1))),
          )
          .toList();
      expect(currentStreak(entries, today), 2);
    });

    test('is 0 when nothing was logged', () {
      expect(currentStreak([], today), 0);
    });

    test('stops at a missing day', () {
      final entries = [
        MoodEntry(id: 'a', date: today, level: 4),
        MoodEntry(
          id: 'b',
          date: today.subtract(const Duration(days: 2)),
          level: 4,
        ),
      ];
      expect(currentStreak(entries, today), 1);
    });
  });

  group('mostCommonLevel', () {
    test('picks the level logged most often', () {
      final entries = entriesFor([4, 4, 3, 5, 4]);
      expect(mostCommonLevel(entries), 4);
    });

    test('is 0 with no entries', () {
      expect(mostCommonLevel([]), 0);
    });
  });

  group('MoodEntry json', () {
    test('round trips through toJson and fromJson', () {
      final entry = MoodEntry(
        id: 'x',
        date: DateTime(2026, 12, 9),
        level: 4,
        note: 'Good day',
        tags: ['Study', 'Friends'],
      );
      final restored = MoodEntry.fromJson(entry.toJson());
      expect(restored.id, 'x');
      expect(restored.level, 4);
      expect(restored.note, 'Good day');
      expect(restored.tags, ['Study', 'Friends']);
    });
  });

  test('formatShortDate gives a short readable date', () {
    expect(formatShortDate(DateTime(2026, 12, 9)), 'Wed, 9 Dec');
  });
}
