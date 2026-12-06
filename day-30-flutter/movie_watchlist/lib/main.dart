import 'package:flutter/material.dart';

import 'models.dart';
import 'movie_store.dart';
import 'sample_data.dart';

void main() {
  runApp(const MovieWatchlistApp());
}

class MovieWatchlistApp extends StatelessWidget {
  const MovieWatchlistApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Movie Watchlist',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF0F766E),
          brightness: Brightness.light,
        ),
        useMaterial3: true,
      ),
      home: const WatchlistPage(),
    );
  }
}

class WatchlistPage extends StatefulWidget {
  const WatchlistPage({super.key});

  @override
  State<WatchlistPage> createState() => _WatchlistPageState();
}

class _WatchlistPageState extends State<WatchlistPage> {
  final _store = MovieStore();
  List<Movie> _movies = [];
  bool _loading = true;

  WatchFilter _filter = WatchFilter.all;
  String _genre = 'All genres';
  SortOrder _sort = SortOrder.recent;
  String _query = '';

  @override
  void initState() {
    super.initState();
    _loadMovies();
  }

  Future<void> _loadMovies() async {
    final saved = await _store.load();
    setState(() {
      _movies = saved.isEmpty ? sampleMovies() : saved;
      _loading = false;
    });
    if (saved.isEmpty) {
      await _store.save(_movies);
    }
  }

  Future<void> _save() => _store.save(_movies);

  List<Movie> get _visible {
    var list = _movies;
    if (_query.isNotEmpty) {
      list = list
          .where((m) => m.title.toLowerCase().contains(_query.toLowerCase()))
          .toList();
    }
    list = filterMovies(list, _filter, _genre);
    return sortMovies(list, _sort);
  }

  void _toggleWatched(Movie movie) {
    setState(() {
      final index = _movies.indexWhere((m) => m.id == movie.id);
      final toggled = movie.copyWith(
        watched: !movie.watched,
        rating: !movie.watched ? movie.rating : 0,
      );
      _movies[index] = toggled;
    });
    _save();
  }

  void _rateMovie(Movie movie, int stars) {
    setState(() {
      final index = _movies.indexWhere((m) => m.id == movie.id);
      _movies[index] = movie.copyWith(rating: stars, watched: true);
    });
    _save();
  }

  void _deleteMovie(Movie movie) {
    final index = _movies.indexWhere((m) => m.id == movie.id);
    setState(() => _movies.removeAt(index));
    _save();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${movie.title} removed'),
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () {
            setState(() => _movies.insert(index, movie));
            _save();
          },
        ),
      ),
    );
  }

  Future<void> _showAddDialog() async {
    final titleController = TextEditingController();
    final yearController = TextEditingController(
      text: DateTime.now().year.toString(),
    );
    var genre = genres.first;
    final formKey = GlobalKey<FormState>();

    final added = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Add a movie'),
          content: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: titleController,
                  autofocus: true,
                  decoration: const InputDecoration(labelText: 'Title'),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Enter a title';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: genre,
                  decoration: const InputDecoration(labelText: 'Genre'),
                  items: genres
                      .map((g) => DropdownMenuItem(value: g, child: Text(g)))
                      .toList(),
                  onChanged: (value) {
                    if (value != null) genre = value;
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: yearController,
                  decoration: const InputDecoration(labelText: 'Year'),
                  keyboardType: TextInputType.number,
                  validator: (value) {
                    final year = int.tryParse(value ?? '');
                    if (year == null || year < 1888 || year > 2100) {
                      return 'Enter a valid year';
                    }
                    return null;
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                if (formKey.currentState!.validate()) {
                  Navigator.pop(context, true);
                }
              },
              child: const Text('Add'),
            ),
          ],
        );
      },
    );

    if (added == true) {
      final movie = Movie(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        title: titleController.text.trim(),
        genre: genre,
        year: int.parse(yearController.text.trim()),
      );
      setState(() => _movies.insert(0, movie));
      await _save();
    }
  }

  void _showDetails(Movie movie) {
    showModalBottomSheet<void>(
      context: context,
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(movie.title, style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 4),
              Text('${movie.genre} · ${movie.year}'),
              const SizedBox(height: 16),
              const Text('Your rating'),
              const SizedBox(height: 4),
              StarPicker(
                rating: movie.rating,
                onRated: (stars) {
                  _rateMovie(movie, stars);
                  Navigator.pop(context);
                },
              ),
              const SizedBox(height: 8),
              Text(
                movie.watched
                    ? 'Tap a star to change the rating.'
                    : 'Rating a movie marks it as watched.',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  OutlinedButton.icon(
                    onPressed: () {
                      _toggleWatched(movie);
                      Navigator.pop(context);
                    },
                    icon: Icon(
                      movie.watched
                          ? Icons.visibility_off_outlined
                          : Icons.check,
                    ),
                    label: Text(
                      movie.watched ? 'Move to watchlist' : 'Mark watched',
                    ),
                  ),
                  const Spacer(),
                  TextButton.icon(
                    onPressed: () {
                      Navigator.pop(context);
                      _deleteMovie(movie);
                    },
                    icon: const Icon(Icons.delete_outline),
                    label: const Text('Delete'),
                    style: TextButton.styleFrom(
                      foregroundColor: Theme.of(context).colorScheme.error,
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final watched = _movies.where((m) => m.watched).length;
    final avg = averageRating(_movies);
    final visible = _visible;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Movie Watchlist'),
        actions: [
          PopupMenuButton<SortOrder>(
            icon: const Icon(Icons.sort),
            tooltip: 'Sort',
            initialValue: _sort,
            onSelected: (order) => setState(() => _sort = order),
            itemBuilder: (context) => const [
              PopupMenuItem(
                value: SortOrder.recent,
                child: Text('Recently added'),
              ),
              PopupMenuItem(value: SortOrder.title, child: Text('Title A–Z')),
              PopupMenuItem(value: SortOrder.year, child: Text('Newest year')),
              PopupMenuItem(
                value: SortOrder.rating,
                child: Text('Highest rated'),
              ),
            ],
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showAddDialog,
        icon: const Icon(Icons.add),
        label: const Text('Add movie'),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                  child: _SummaryCard(
                    total: _movies.length,
                    watched: watched,
                    average: avg,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                  child: TextField(
                    decoration: const InputDecoration(
                      hintText: 'Search movies',
                      prefixIcon: Icon(Icons.search),
                      border: OutlineInputBorder(),
                    ),
                    onChanged: (value) => setState(() => _query = value),
                  ),
                ),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Row(
                    children: [
                      for (final entry in {
                        WatchFilter.all: 'All',
                        WatchFilter.toWatch: 'To watch',
                        WatchFilter.watched: 'Watched',
                      }.entries)
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          child: FilterChip(
                            label: Text(entry.value),
                            selected: _filter == entry.key,
                            onSelected: (_) =>
                                setState(() => _filter = entry.key),
                          ),
                        ),
                      const SizedBox(width: 8),
                      DropdownButton<String>(
                        value: _genre,
                        underline: const SizedBox(),
                        items: ['All genres', ...genres]
                            .map(
                              (g) => DropdownMenuItem(value: g, child: Text(g)),
                            )
                            .toList(),
                        onChanged: (value) {
                          if (value != null) {
                            setState(() => _genre = value);
                          }
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 4),
                Expanded(
                  child: visible.isEmpty
                      ? Center(
                          child: Text(
                            _movies.isEmpty
                                ? 'No movies yet. Tap Add movie to start your list.'
                                : 'Nothing matches these filters.',
                            textAlign: TextAlign.center,
                          ),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.fromLTRB(12, 4, 12, 80),
                          itemCount: visible.length,
                          itemBuilder: (context, index) {
                            final movie = visible[index];
                            return MovieTile(
                              movie: movie,
                              onToggle: () => _toggleWatched(movie),
                              onTap: () => _showDetails(movie),
                            );
                          },
                        ),
                ),
              ],
            ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  final int total;
  final int watched;
  final double average;

  const _SummaryCard({
    required this.total,
    required this.watched,
    required this.average,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      color: scheme.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            _SummaryItem(label: 'Total', value: '$total'),
            _SummaryItem(label: 'Watched', value: '$watched'),
            _SummaryItem(label: 'To watch', value: '${total - watched}'),
            _SummaryItem(
              label: 'Avg rating',
              value: average == 0 ? '—' : average.toStringAsFixed(1),
            ),
          ],
        ),
      ),
    );
  }
}

class _SummaryItem extends StatelessWidget {
  final String label;
  final String value;

  const _SummaryItem({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(value, style: Theme.of(context).textTheme.titleLarge),
        Text(label, style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }
}

class MovieTile extends StatelessWidget {
  final Movie movie;
  final VoidCallback onToggle;
  final VoidCallback onTap;

  const MovieTile({
    super.key,
    required this.movie,
    required this.onToggle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 4),
      child: ListTile(
        onTap: onTap,
        leading: Checkbox(value: movie.watched, onChanged: (_) => onToggle()),
        title: Text(
          movie.title,
          style: TextStyle(
            decoration: movie.watched ? TextDecoration.lineThrough : null,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('${movie.genre} · ${movie.year}'),
            if (movie.rating > 0) ...[
              const SizedBox(height: 2),
              StarRow(rating: movie.rating, size: 14),
            ],
          ],
        ),
        trailing: movie.watched
            ? const Icon(Icons.check_circle, color: Colors.teal)
            : const Icon(Icons.chevron_right),
      ),
    );
  }
}

class StarRow extends StatelessWidget {
  final int rating;
  final double size;

  const StarRow({super.key, required this.rating, this.size = 18});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(5, (index) {
        return Icon(
          index < rating ? Icons.star : Icons.star_border,
          size: size,
          color: Colors.amber[700],
        );
      }),
    );
  }
}

class StarPicker extends StatelessWidget {
  final int rating;
  final ValueChanged<int> onRated;

  const StarPicker({super.key, required this.rating, required this.onRated});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(5, (index) {
        final star = index + 1;
        return IconButton(
          onPressed: () => onRated(star),
          icon: Icon(
            star <= rating ? Icons.star : Icons.star_border,
            color: Colors.amber[700],
          ),
          tooltip: '$star star${star == 1 ? '' : 's'}',
        );
      }),
    );
  }
}
