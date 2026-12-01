import 'package:attendance_tracker/models.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Subject percentage', () {
    test('is zero with no classes held', () {
      final subject = Subject(id: '1', name: 'OS', colorValue: 0xFF000000);
      expect(subject.percentage, 0);
      expect(subject.isBelowRequired, isFalse);
    });

    test('computes attended over held', () {
      final subject = Subject(
        id: '1',
        name: 'OS',
        colorValue: 0xFF000000,
        classesHeld: 20,
        classesAttended: 15,
      );
      expect(subject.percentage, 75);
      expect(subject.isBelowRequired, isFalse);
    });

    test('flags below the 75 percent requirement', () {
      final subject = Subject(
        id: '1',
        name: 'OS',
        colorValue: 0xFF000000,
        classesHeld: 20,
        classesAttended: 14,
      );
      expect(subject.isBelowRequired, isTrue);
    });
  });

  group('catching up and missing classes', () {
    test('classes needed to reach 75 percent', () {
      final subject = Subject(
        id: '1',
        name: 'SCaD',
        colorValue: 0xFF000000,
        classesHeld: 20,
        classesAttended: 14,
      );
      // 14/20 = 70%. Attending 4 more in a row gives 18/24 = 75%.
      expect(subject.classesNeededToReachTarget(), 4);
    });

    test('no classes needed when already at target', () {
      final subject = Subject(
        id: '1',
        name: 'MAD',
        colorValue: 0xFF000000,
        classesHeld: 20,
        classesAttended: 16,
      );
      expect(subject.classesNeededToReachTarget(), 0);
    });

    test('classes that can still be missed', () {
      final subject = Subject(
        id: '1',
        name: 'MAD',
        colorValue: 0xFF000000,
        classesHeld: 20,
        classesAttended: 19,
      );
      // 19/20 = 95%. Missing 5 more gives 19/25 = 76%, missing 6 gives 73%.
      expect(subject.classesCanStillMiss(), 5);
    });
  });

  test('overall percentage across subjects', () {
    final subjects = [
      Subject(
        id: '1',
        name: 'A',
        colorValue: 0xFF000000,
        classesHeld: 10,
        classesAttended: 8,
      ),
      Subject(
        id: '2',
        name: 'B',
        colorValue: 0xFF000000,
        classesHeld: 10,
        classesAttended: 10,
      ),
    ];
    expect(overallPercentage(subjects), 90);
    expect(overallPercentage([]), 0);
  });

  test('subject round-trips through JSON', () {
    final subject = Subject(
      id: '1',
      name: 'OS',
      colorValue: 0xFF123456,
      classesHeld: 12,
      classesAttended: 9,
    );
    final restored = Subject.fromJson(subject.toJson());
    expect(restored.name, 'OS');
    expect(restored.colorValue, 0xFF123456);
    expect(restored.classesHeld, 12);
    expect(restored.classesAttended, 9);
    expect(restored.requiredPercent, 75);
  });
}
