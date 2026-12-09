import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mood_tracker/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  // The home screen is taller than the default test viewport,
  // so give the tests a taller screen.
  void useTallScreen(WidgetTester tester) {
    tester.view.physicalSize = const Size(800, 1800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }

  testWidgets('home screen shows the mood picker and sample history', (
    WidgetTester tester,
  ) async {
    useTallScreen(tester);
    await tester.pumpWidget(const MoodTrackerApp());
    await tester.pumpAndSettle();

    expect(find.text('Mood Tracker'), findsOneWidget);
    expect(find.text('How are you feeling today?'), findsOneWidget);
    expect(find.text('Great'), findsOneWidget);
    expect(find.text('Bad'), findsOneWidget);
    expect(find.text("Save today's mood"), findsOneWidget);
    expect(find.text('Last 7 days'), findsOneWidget);
    expect(find.text('History'), findsOneWidget);
    expect(find.text('Cricket with friends in the evening.'), findsOneWidget);
  });

  testWidgets('saving without picking a mood shows a message', (
    WidgetTester tester,
  ) async {
    useTallScreen(tester);
    await tester.pumpWidget(const MoodTrackerApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text("Save today's mood"));
    await tester.pump();

    expect(find.text('Pick a mood first'), findsOneWidget);
  });

  testWidgets('picking a mood and saving adds today to the history', (
    WidgetTester tester,
  ) async {
    useTallScreen(tester);
    await tester.pumpWidget(const MoodTrackerApp());
    await tester.pumpAndSettle();

    // The mood picker comes first in the tree, before the summary card
    // that can show the same word.
    await tester.tap(find.text('Good').first);
    await tester.pump();
    await tester.enterText(
      find.byType(TextField),
      'Finished the assignment early',
    );
    await tester.tap(find.text("Save today's mood"));
    await tester.pumpAndSettle();

    expect(find.text('Mood saved'), findsOneWidget);
    expect(find.text('Finished the assignment early'), findsOneWidget);
  });
}
