class Movie {
  final String id;
  final String title;
  final String genre;
  final int year;
  final bool watched;
  final int rating; // 0 to 5, 0 means not rated yet

  const Movie({
    required this.id,
    required this.title,
    required this.genre,
    required this.year,
    this.watched = false,
    this.rating = 0,
  });

  Movie copyWith({
    String? title,
    String? genre,
    int? year,
    bool? watched,
    int? rating,
  }) {
    return Movie(
      id: id,
      title: title ?? this.title,
      genre: genre ?? this.genre,
      year: year ?? this.year,
      watched: watched ?? this.watched,
      rating: rating ?? this.rating,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'genre': genre,
    'year': year,
    'watched': watched,
    'rating': rating,
  };

  factory Movie.fromJson(Map<String, dynamic> json) {
    return Movie(
      id: json['id'] as String,
      title: json['title'] as String,
      genre: json['genre'] as String,
      year: json['year'] as int,
      watched: json['watched'] as bool? ?? false,
      rating: json['rating'] as int? ?? 0,
    );
  }
}

const List<String> genres = [
  'Action',
  'Animation',
  'Comedy',
  'Drama',
  'Horror',
  'Romance',
  'Sci-Fi',
  'Thriller',
];

enum WatchFilter { all, toWatch, watched }

enum SortOrder { recent, title, year, rating }

// Only the movies matching the filter and genre. 'All genres' means no
// genre filtering.
List<Movie> filterMovies(List<Movie> movies, WatchFilter filter, String genre) {
  return movies.where((movie) {
    if (filter == WatchFilter.toWatch && movie.watched) return false;
    if (filter == WatchFilter.watched && !movie.watched) return false;
    if (genre != 'All genres' && movie.genre != genre) return false;
    return true;
  }).toList();
}

List<Movie> sortMovies(List<Movie> movies, SortOrder order) {
  final sorted = List<Movie>.from(movies);
  switch (order) {
    case SortOrder.title:
      sorted.sort((a, b) => a.title.compareTo(b.title));
    case SortOrder.year:
      sorted.sort((a, b) => b.year.compareTo(a.year));
    case SortOrder.rating:
      sorted.sort((a, b) => b.rating.compareTo(a.rating));
    case SortOrder.recent:
      break; // list order is already newest first
  }
  return sorted;
}

// Average of the ratings that were actually given, 0 when nothing is rated.
double averageRating(List<Movie> movies) {
  final rated = movies.where((m) => m.rating > 0).toList();
  if (rated.isEmpty) return 0;
  final total = rated.fold<int>(0, (sum, m) => sum + m.rating);
  return total / rated.length;
}
