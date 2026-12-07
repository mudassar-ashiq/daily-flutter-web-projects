import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:water_tracker/main.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('shows the goal and the sample day total', (tester) async {
    await tester.pumpWidget(const WaterTrackerApp());
    await tester.pumpAndSettle();

    expect(find.text('Water Tracker'), findsOneWidget);
    expect(find.text('of 2 L today'), findsOneWidget);
    expect(find.text('Last 7 days'), findsOneWidget);
    await tester.scrollUntilVisible(find.text("Today's drinks"), 200);
    expect(find.text("Today's drinks"), findsOneWidget);
  });

  testWidgets('tapping the bottle button adds 500 ml', (tester) async {
    await tester.pumpWidget(const WaterTrackerApp());
    await tester.pumpAndSettle();

    // Sample data has 1000 ml for today, so adding a bottle makes 1.5 L.
    // It shows twice: once in the progress ring, once on today's chart bar.
    await tester.tap(find.text('Bottle · 500 ml'));
    await tester.pumpAndSettle();

    expect(find.text('1.5 L'), findsNWidgets(2));
  });

  testWidgets('quick-add buttons are all present', (tester) async {
    await tester.pumpWidget(const WaterTrackerApp());
    await tester.pumpAndSettle();

    expect(find.text('Glass · 250 ml'), findsOneWidget);
    expect(find.text('Bottle · 500 ml'), findsOneWidget);
    expect(find.text('Custom'), findsOneWidget);
  });
}
