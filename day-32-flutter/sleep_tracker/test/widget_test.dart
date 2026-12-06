import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sleep_tracker/main.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('shows the title, summary and sample nights', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const SleepTrackerApp());
    await tester.pumpAndSettle();

    expect(find.text('Sleep Tracker'), findsOneWidget);
    expect(find.text('Average this week'), findsOneWidget);
    expect(find.text('Last 7 nights'), findsOneWidget);
    expect(find.text('Nights'), findsOneWidget);
    // The newest sample night is today's entry, at the top of the list.
    expect(
      find.textContaining('Early night before a morning class'),
      findsOneWidget,
    );
  });

  testWidgets('tapping + opens the log sheet', (WidgetTester tester) async {
    await tester.pumpWidget(const SleepTrackerApp());
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.add));
    await tester.pumpAndSettle();

    expect(find.text('Log a night'), findsOneWidget);
    expect(find.text('Save night'), findsOneWidget);
  });

  testWidgets('saving a night from the sheet adds it to the list', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const SleepTrackerApp());
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.add));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Slept through the alarm');
    await tester.tap(find.text('Save night'));
    await tester.pumpAndSettle();

    expect(find.text('Log a night'), findsNothing);
    // Yesterday is the default night, second in the list, so scroll it
    // into view before checking for the note.
    await tester.drag(find.byType(ListView), const Offset(0, -300));
    await tester.pumpAndSettle();
    expect(find.textContaining('Slept through the alarm'), findsOneWidget);
  });
}
