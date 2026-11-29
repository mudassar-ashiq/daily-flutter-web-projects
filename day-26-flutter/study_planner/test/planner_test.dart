import 'package:flutter_test/flutter_test.dart';
import 'package:study_planner/models.dart';

void main() {
  group('StudyTask', () {
    test('overdue when due date has passed and not done', () {
      final now = DateTime(2026, 11, 29);
      final task = StudyTask(
        id: '1',
        title: 'Late task',
        subjectId: 'os',
        dueDate: DateTime(2026, 11, 27),
      );
      expect(task.isOverdue(now), isTrue);

      task.done = true;
      expect(task.isOverdue(now), isFalse);
    });

    test('due this week covers today through seven days ahead', () {
      final now = DateTime(2026, 11, 29);
      final soon = StudyTask(
        id: '1',
        title: 'Soon',
        subjectId: 'os',
        dueDate: DateTime(2026, 12, 3),
      );
      final later = StudyTask(
        id: '2',
        title: 'Later',
        subjectId: 'os',
        dueDate: DateTime(2026, 12, 20),
      );
      expect(soon.isDueThisWeek(now), isTrue);
      expect(later.isDueThisWeek(now), isFalse);
    });

    test('json round trip keeps every field', () {
      final task = StudyTask(
        id: '1',
        title: 'Read chapter 4',
        subjectId: 'mad',
        dueDate: DateTime(2026, 12, 2),
        done: true,
      );
      final restored = StudyTask.decodeList(StudyTask.encodeList([task]));
      expect(restored, hasLength(1));
      expect(restored.first.title, 'Read chapter 4');
      expect(restored.first.subjectId, 'mad');
      expect(restored.first.dueDate, DateTime(2026, 12, 2));
      expect(restored.first.done, isTrue);
    });
  });

  group('subjectProgress', () {
    test('half done when one of two tasks is done', () {
      final tasks = [
        StudyTask(
          id: '1',
          title: 'A',
          subjectId: 'os',
          dueDate: DateTime(2026, 12, 1),
          done: true,
        ),
        StudyTask(
          id: '2',
          title: 'B',
          subjectId: 'os',
          dueDate: DateTime(2026, 12, 2),
        ),
        StudyTask(
          id: '3',
          title: 'C',
          subjectId: 'mad',
          dueDate: DateTime(2026, 12, 2),
        ),
      ];
      expect(subjectProgress('os', tasks), 0.5);
      expect(subjectProgress('mad', tasks), 0.0);
      expect(subjectProgress('none', tasks), 0.0);
    });
  });

  group('dueLabel', () {
    test('labels today, tomorrow and overdue correctly', () {
      final now = DateTime(2026, 11, 29, 10, 30);
      expect(dueLabel(DateTime(2026, 11, 29), now: now), 'Due today');
      expect(dueLabel(DateTime(2026, 11, 30), now: now), 'Due tomorrow');
      expect(dueLabel(DateTime(2026, 12, 2), now: now), 'Due in 3 days');
      expect(dueLabel(DateTime(2026, 11, 27), now: now), 'Overdue by 2 days');
    });
  });
}
