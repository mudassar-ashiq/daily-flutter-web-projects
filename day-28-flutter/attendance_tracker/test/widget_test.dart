import 'package:attendance_tracker/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('home shows the sample subjects and overall attendance', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const AttendanceApp());
    await tester.pumpAndSettle();

    expect(find.text('Attendance Tracker'), findsOneWidget);
    expect(find.text('Overall attendance'), findsOneWidget);
    expect(find.text('Mobile Application Development'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Operating Systems'), 200);
    expect(find.text('Operating Systems'), findsOneWidget);
    expect(find.text('Present'), findsWidgets);
  });

  testWidgets('tapping Present raises the attended count', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const AttendanceApp());
    await tester.pumpAndSettle();

    expect(find.text('21 of 24 classes attended'), findsOneWidget);
    await tester.tap(find.text('Present').first);
    await tester.pumpAndSettle();
    expect(find.text('22 of 25 classes attended'), findsOneWidget);
  });

  testWidgets('tapping Absent raises only the held count', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const AttendanceApp());
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('18 of 20 classes attended'),
      200,
    );
    expect(find.text('18 of 20 classes attended'), findsOneWidget);
    // Operating Systems is the third subject card.
    final absentButtons = find.widgetWithText(OutlinedButton, 'Absent');
    await tester.tap(absentButtons.at(2));
    await tester.pumpAndSettle();
    expect(find.text('18 of 21 classes attended'), findsOneWidget);
  });
}
