import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'models.dart';

class MovieStore {
  static const _key = 'movie_watchlist_movies';

  Future<List<Movie>> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null) return [];
    final decoded = jsonDecode(raw) as List;
    return decoded
        .map((item) => Movie.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<void> save(List<Movie> movies) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = jsonEncode(movies.map((m) => m.toJson()).toList());
    await prefs.setString(_key, raw);
  }
}
