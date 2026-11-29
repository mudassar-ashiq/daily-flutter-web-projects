import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:study_planner/main.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('shows the planner title and starter subjects', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const StudyPlannerApp());
    await tester.pumpAndSettle();

    expect(find.text('Study planner'), findsOneWidget);
    expect(find.text('Mobile App Dev'), findsOneWidget);
    expect(find.text('Operating Systems'), findsOneWidget);
    expect(find.widgetWithText(FilterChip, 'Due this week'), findsOneWidget);
  });

  testWidgets('starter tasks are listed with due labels', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const StudyPlannerApp());
    await tester.pumpAndSettle();

    expect(find.text('Revise quiz prep notes'), findsOneWidget);
    expect(find.text('Finish lab assignment'), findsOneWidget);
    expect(find.text('Draft internship email'), findsOneWidget);
  });

  testWidgets('tapping a task checkbox marks it done', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const StudyPlannerApp());
    await tester.pumpAndSettle();

    // The second checkbox belongs to "Revise quiz prep notes"
    // (the first task is the already-done one due today).
    await tester.tap(find.byType(Checkbox).at(1));
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(FilterChip, 'Done'));
    await tester.pumpAndSettle();

    expect(find.text('Revise quiz prep notes'), findsOneWidget);
    expect(find.text('Finish lab assignment'), findsNothing);
  });

  testWidgets('filter chips switch the visible list', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const StudyPlannerApp());
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(FilterChip, 'Done'));
    await tester.pumpAndSettle();

    expect(find.text('Draft internship email'), findsOneWidget);
    expect(find.text('Revise quiz prep notes'), findsNothing);
  });
}
