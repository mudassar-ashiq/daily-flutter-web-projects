import 'models.dart';

// A few well-known films so the list is not empty on first run.
List<Movie> sampleMovies() {
  return const [
    Movie(
      id: 'm1',
      title: 'The Shawshank Redemption',
      genre: 'Drama',
      year: 1994,
      watched: true,
      rating: 5,
    ),
    Movie(
      id: 'm2',
      title: 'Inception',
      genre: 'Sci-Fi',
      year: 2010,
      watched: true,
      rating: 5,
    ),
    Movie(
      id: 'm3',
      title: 'The Dark Knight',
      genre: 'Action',
      year: 2008,
      watched: true,
      rating: 4,
    ),
    Movie(id: 'm4', title: 'Interstellar', genre: 'Sci-Fi', year: 2014),
    Movie(id: 'm5', title: 'Coco', genre: 'Animation', year: 2017),
    Movie(
      id: 'm6',
      title: '3 Idiots',
      genre: 'Comedy',
      year: 2009,
      watched: true,
      rating: 5,
    ),
    Movie(id: 'm7', title: 'Dune', genre: 'Sci-Fi', year: 2021),
    Movie(id: 'm8', title: 'The Godfather', genre: 'Drama', year: 1972),
  ];
}
