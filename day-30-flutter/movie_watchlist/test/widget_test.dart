import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:movie_watchlist/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('shows the starter movies and the summary counts', (
    tester,
  ) async {
    await tester.pumpWidget(const MovieWatchlistApp());
    await tester.pumpAndSettle();

    expect(find.text('Movie Watchlist'), findsOneWidget);
    expect(find.text('The Shawshank Redemption'), findsOneWidget);
    expect(find.text('Inception'), findsOneWidget);
    expect(find.text('Total'), findsOneWidget);
    // 'Watched' is both a summary label and a filter chip.
    expect(find.text('Watched'), findsWidgets);
  });

  testWidgets('filter chips narrow the list to unwatched movies', (
    tester,
  ) async {
    await tester.pumpWidget(const MovieWatchlistApp());
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(FilterChip, 'To watch'));
    await tester.pumpAndSettle();

    expect(find.text('The Shawshank Redemption'), findsNothing);
    expect(find.text('Interstellar'), findsOneWidget);
    expect(find.text('Dune'), findsOneWidget);
  });

  testWidgets('search finds a movie by part of its title', (tester) async {
    await tester.pumpWidget(const MovieWatchlistApp());
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'dune');
    await tester.pumpAndSettle();

    expect(find.text('Dune'), findsOneWidget);
    expect(find.text('Inception'), findsNothing);
  });

  testWidgets('tapping a movie opens its detail sheet with a rating picker', (
    tester,
  ) async {
    // Taller viewport so all eight starter movies are on screen.
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(const MovieWatchlistApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Dune'));
    await tester.pumpAndSettle();

    expect(find.text('Your rating'), findsOneWidget);
    expect(find.text('Mark watched'), findsOneWidget);
  });

  testWidgets('add dialog validates an empty title', (tester) async {
    await tester.pumpWidget(const MovieWatchlistApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Add movie'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add'));
    await tester.pump();

    expect(find.text('Enter a title'), findsOneWidget);
  });
}
