# Movie Watchlist

A simple Flutter app for keeping a list of movies you want to watch and
movies you have already seen. I built it because I kept forgetting which
films friends had recommended to me, and a notes app was not really made
for that.

## What it does

- Eight well-known films to start with, so the list is not empty
- Add your own movies with a title, genre and year
- Mark a movie watched with one tap, or move it back to the watchlist
- Rate a watched movie from 1 to 5 stars
- Filter by All, To watch or Watched, filter by genre, and search by title
- Sort by recently added, title, newest year or highest rating
- Summary at the top: total movies, watched, still to watch, average rating
- Delete a movie with undo if you tap it by mistake
- Everything is saved on the device with shared_preferences

## How to run it

```bash
flutter pub get
flutter run
```

## What I practised

- A model class with toJson/fromJson and copyWith
- Filtering and sorting lists with small pure functions
- A star rating picker and a detail bottom sheet
- Saving a list of objects as JSON in shared_preferences
- Unit tests for the model, filters and sorting, widget tests for the list,
  filters, search and the add form
