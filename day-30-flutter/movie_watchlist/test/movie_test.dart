import 'package:flutter_test/flutter_test.dart';
import 'package:movie_watchlist/models.dart';

void main() {
  group('Movie model', () {
    test('toJson and fromJson round trip keeps every field', () {
      const movie = Movie(
        id: 'x1',
        title: 'Test Film',
        genre: 'Drama',
        year: 2020,
        watched: true,
        rating: 4,
      );
      final restored = Movie.fromJson(movie.toJson());
      expect(restored.id, 'x1');
      expect(restored.title, 'Test Film');
      expect(restored.genre, 'Drama');
      expect(restored.year, 2020);
      expect(restored.watched, true);
      expect(restored.rating, 4);
    });

    test('copyWith changes only the given fields', () {
      const movie = Movie(
        id: 'x2',
        title: 'Old Title',
        genre: 'Comedy',
        year: 2019,
      );
      final updated = movie.copyWith(watched: true, rating: 3);
      expect(updated.title, 'Old Title');
      expect(updated.watched, true);
      expect(updated.rating, 3);
    });
  });

  group('filterMovies', () {
    final movies = [
      const Movie(id: '1', title: 'A', genre: 'Drama', year: 2020),
      const Movie(
        id: '2',
        title: 'B',
        genre: 'Comedy',
        year: 2021,
        watched: true,
        rating: 4,
      ),
      const Movie(
        id: '3',
        title: 'C',
        genre: 'Drama',
        year: 2022,
        watched: true,
        rating: 5,
      ),
    ];

    test('toWatch filter leaves out watched movies', () {
      final result = filterMovies(movies, WatchFilter.toWatch, 'All genres');
      expect(result.map((m) => m.id), ['1']);
    });

    test('watched filter leaves out unwatched movies', () {
      final result = filterMovies(movies, WatchFilter.watched, 'All genres');
      expect(result.map((m) => m.id), ['2', '3']);
    });

    test('genre filter only keeps that genre', () {
      final result = filterMovies(movies, WatchFilter.all, 'Drama');
      expect(result.map((m) => m.id), ['1', '3']);
    });
  });

  group('sortMovies', () {
    final movies = [
      const Movie(
        id: '1',
        title: 'Zulu',
        genre: 'Action',
        year: 2000,
        watched: true,
        rating: 2,
      ),
      const Movie(
        id: '2',
        title: 'Alpha',
        genre: 'Drama',
        year: 2020,
        watched: true,
        rating: 5,
      ),
      const Movie(id: '3', title: 'Mid', genre: 'Comedy', year: 2010),
    ];

    test('sorts by title A to Z', () {
      final result = sortMovies(movies, SortOrder.title);
      expect(result.map((m) => m.title), ['Alpha', 'Mid', 'Zulu']);
    });

    test('sorts by newest year first', () {
      final result = sortMovies(movies, SortOrder.year);
      expect(result.map((m) => m.year), [2020, 2010, 2000]);
    });

    test('sorts by highest rating first', () {
      final result = sortMovies(movies, SortOrder.rating);
      expect(result.map((m) => m.rating), [5, 2, 0]);
    });
  });

  group('averageRating', () {
    test('averages only movies that were rated', () {
      final movies = [
        const Movie(id: '1', title: 'A', genre: 'Drama', year: 2020),
        const Movie(
          id: '2',
          title: 'B',
          genre: 'Drama',
          year: 2020,
          watched: true,
          rating: 4,
        ),
        const Movie(
          id: '3',
          title: 'C',
          genre: 'Drama',
          year: 2020,
          watched: true,
          rating: 5,
        ),
      ];
      expect(averageRating(movies), 4.5);
    });

    test('is 0 when nothing has a rating', () {
      const movies = [Movie(id: '1', title: 'A', genre: 'Drama', year: 2020)];
      expect(averageRating(movies), 0);
    });
  });
}
